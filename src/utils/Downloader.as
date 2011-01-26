package utils
{
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	import flash.events.ProgressEvent;
	import flash.events.SecurityErrorEvent;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.net.URLRequest;
	import flash.net.URLRequestHeader;
	import flash.net.URLRequestMethod;
	import flash.net.URLStream;
	import flash.utils.ByteArray;
	import flash.utils.CompressionAlgorithm;
	
	import mx.controls.Alert;
	import mx.core.Application;
	
	import utils.gzip.GZIPEncoder;
	import utils.gzip.GZIPFile;
	
	public class Downloader extends EventDispatcher
	{
		private var fileData:ByteArray = new ByteArray();
		private var uncompressedData:ByteArray;
		private var fileStream:FileStream = new FileStream();
		private var urlStream:URLStream = new URLStream();
		private var encoder:GZIPEncoder = new GZIPEncoder();
		
		private var _file:File;
		
		public function get file():File
		{
			return _file;
		}

		/**
		 * Constructor
		 */
		public function Downloader()
		{
			fileStream.addEventListener(IOErrorEvent.IO_ERROR, ioError);
			
			//urlStream.dataFormat=URLLoaderDataFormat.BINARY;
			urlStream.addEventListener(ProgressEvent.PROGRESS, recieveData);
			urlStream.addEventListener(Event.COMPLETE, downloadComplete);
			urlStream.addEventListener(IOErrorEvent.IO_ERROR, ioError);
			urlStream.addEventListener(SecurityErrorEvent.SECURITY_ERROR, securityError);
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

				//urlLoader.load(request);
				
				urlStream.load(request);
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
		
		private function recieveData(event:ProgressEvent):void
		{
			dispatchEvent(event);
			
			// chunk of new data
			var fileDataChunk:ByteArray = new ByteArray();
			
			// read bytes from the internet using URLStream
			urlStream.readBytes(fileDataChunk, 0, urlStream.bytesAvailable);
			
			fileData.writeBytes(fileDataChunk, 0, fileDataChunk.length);
		}

		/**
		 * File download complete hangler
		 * @param event
		 */
		private function downloadComplete(event:Event):void
		{
			urlStream.close();
			
			fileData.position = 0;

			try {
				var gzipData:GZIPFile = encoder.parseGZIPData(fileData);
				uncompressedData = gzipData.getCompressedData();
				uncompressedData.uncompress(CompressionAlgorithm.DEFLATE);
				//Alert.show("fileData:"+fileData.length+"\r\nwriteTo:"+_file.nativePath, "Info", 4, mx.core.Application.application as Sprite);
			} catch (error:Error) {
				//Alert.show(error.message, "Error", 4, mx.core.Application.application as Sprite);
				uncompressedData = fileData;
			}
			
			fileData.clear();
			
			fileStream.open(_file, FileMode.WRITE);
			fileStream.writeBytes(uncompressedData, 0, uncompressedData.length);
			fileStream.close();
			
			uncompressedData.clear();
			
			dispatchEvent(event);
		}

		/**
		 * Input/Output Error event handler
		 * @param event
		 */
		private function ioError(event:IOErrorEvent):void
		{
			dispatchEvent(event);
			
			//fileStream.removeEventListener(IOErrorEvent.IO_ERROR, ioError);
			//urlLoader.removeEventListener(Event.COMPLETE, downloadComplete);
			//urlLoader.removeEventListener(IOErrorEvent.IO_ERROR, ioError);
		}
		
		/**
		 * Input/Output Error event handler
		 * @param event
		 */
		private function securityError(event:SecurityErrorEvent):void
		{
			dispatchEvent(event);
		}
	}
}