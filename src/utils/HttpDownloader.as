package utils
{
	import flash.events.Event;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.net.URLLoader;
	import flash.net.URLLoaderDataFormat;
	import flash.net.URLRequest;
	import flash.net.URLRequestHeader;
	import flash.net.URLRequestMethod;
	import flash.utils.ByteArray;
	import flash.utils.CompressionAlgorithm;

	import utils.gzip.GZIPEncoder;
	import utils.gzip.GZIPFile;

	public class HttpDownloader extends EventDispatcher
	{
		private var fileStream:FileStream=new FileStream();
		private var urlLoader:URLLoader=new URLLoader();

		private var _file:File;

		public function get file():File
		{
			return _file;
		}

		/**
		 * Constructor
		 */
		public function HttpDownloader()
		{
			return;
		}

		/**
		 * Method download remote file
		 * @param urlFile
		 * @param saveTo
		 */
		public function load(urlFile:String, saveTo:String=null):void
		{
			if (saveTo == null)
			{
				var pattern:RegExp=/[a-z0-9\-]*\.[a-z]{1,3}$/i;
				saveTo=Settings.PATTERNS_PATH + urlFile.match(pattern)[0];
			}

			_file=File.applicationStorageDirectory.resolvePath(saveTo);

			if (_file.exists && _file.size > 0)
			{
				dispatchEvent(new Event(Event.COMPLETE));
			}
			else
			{
				var request:URLRequest=new URLRequest(urlFile);

				request.requestHeaders.push(new URLRequestHeader("Accept-Encoding", "gzip"), new URLRequestHeader("Accept", "image/x-photoshop-pat"));

				request.method=URLRequestMethod.GET;
				request.userAgent=Settings.USER_AGENT;
				request.useCache=false;
				request.manageCookies=false;
				request.cacheResponse=false;


				urlLoader.dataFormat=URLLoaderDataFormat.BINARY;
				urlLoader.addEventListener(Event.COMPLETE, downloadComplete);
				urlLoader.addEventListener(IOErrorEvent.IO_ERROR, ioError);
				urlLoader.load(request)
			}
		}

		/*
		public function getSize():Number
		{
			var _file:File = File.applicationStorageDirectory.resolvePath(saveTo);
			return _file.size;
		}

		public function getLocation():String
		{
			return File.applicationStorageDirectory.url+'/'+saveTo;
		}
		*/

		/**
		 * File download complete hangler
		 * @param event
		 */
		private function downloadComplete(event:Event):void
		{
			var rawData:ByteArray=URLLoader(event.target).data as ByteArray;
			var encoder:GZIPEncoder=new GZIPEncoder();
			var gzipData:GZIPFile=encoder.parseGZIPData(rawData);
			var uncompressedData:ByteArray=gzipData.getCompressedData();
			uncompressedData.uncompress(CompressionAlgorithm.DEFLATE);

			fileStream.open(_file, FileMode.WRITE);
			fileStream.writeBytes(uncompressedData, 0, uncompressedData.length);
			fileStream.close();

			dispatchEvent(event);
		}

		/**
		 * Input/Output Error event handler
		 * @param event
		 */
		private function ioError(event:IOErrorEvent):void
		{
			dispatchEvent(event);

			urlLoader.removeEventListener(Event.COMPLETE, downloadComplete);
			urlLoader.removeEventListener(IOErrorEvent.IO_ERROR, ioError);
		}
	}
}