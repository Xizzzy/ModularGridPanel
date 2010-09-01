package utils
{
	import flash.events.Event;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	import flash.events.ProgressEvent;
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
	
	import utils.gzip.GZIPEncoder;
	import utils.gzip.GZIPFile;
	
	[Event(name="progress",type="flash.events.ProgressEvent")]
	[Event(name="bufferReady",type="flash.events.Event")]
	
	public class HttpDownloader extends EventDispatcher
	{
		private var defaultBufferSize:uint;
		
		private var urlFile:String;
		private var saveTo:String;
		
		private var userAgent:String = "Modular Grid Panel 0.3 test";
		
		private var fileStream:FileStream = new FileStream();
		private var urlStream:URLStream = new URLStream();
		
		private var bufferDownloaded:Boolean = false;
		
		public static const BUFFER_READY:String = "bufferReady";
		public static const COMPLETE:String = "complete";
		
		private var _file:File;
		
		public function get file():File
		{
			return _file;
		}
		
		//private var fileData:ByteArray;
		//[Bindable]
		
		public function HttpDownloader(defaultBufferSize:uint=50000)
		{
			this.defaultBufferSize = defaultBufferSize;
		}
		
		public function load(urlFile:String, saveTo:String=null):void
		{
			this.urlFile = urlFile;
			
			if(saveTo == null){
				var pattern:RegExp = /[a-z0-9-]*\.[a-z]{1,3}$/i;
				this.saveTo = urlFile.match(pattern)[0];
			}
			else {
				this.saveTo = saveTo;
			}
			
			_file = File.applicationStorageDirectory.resolvePath(this.saveTo);

			if(_file.exists){
				dispatchEvent(new Event(HttpDownloader.COMPLETE));
			} else {
				//fileStream = new FileStream();
				fileStream.open(_file, FileMode.WRITE);
				
				var request:URLRequest = new URLRequest(urlFile);
				
				var encoding:URLRequestHeader = new URLRequestHeader("Accept-Encoding", "gzip");
				var accept:URLRequestHeader = new URLRequestHeader("Accept", "image/x-photoshop-pat");
				
				request.requestHeaders.push(encoding, accept);
				request.method = URLRequestMethod.GET;
				request.userAgent = userAgent;
				request.useCache = false;
				request.manageCookies = false;
				request.cacheResponse = false;
				
				//urlStream = new URLStream();
				
				urlStream.addEventListener(ProgressEvent.PROGRESS, writeFile);
				urlStream.addEventListener(Event.COMPLETE, downloadComplete);
				urlStream.addEventListener(IOErrorEvent.IO_ERROR, ioError);
				
				urlStream.load(request);
				
				bufferDownloaded = false;
			}
		}
		/*
		public function stopDownload():void
		{
			urlStream.close();
			fileStream.close();
		}
		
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
		private function writeFile(event:ProgressEvent):void
		{
			dispatchEvent(event);
			
			// chunk of new data
			var fileDataChunk:ByteArray = new ByteArray();
			
			// read bytes from the internet using URLStream
			urlStream.readBytes(fileDataChunk, 0, urlStream.bytesAvailable);
			
			// uncompress data
			var encoder:GZIPEncoder = new GZIPEncoder();
			var gzipData:GZIPFile = encoder.parseGZIPData(fileDataChunk);
			var uncompressedData:ByteArray = gzipData.getCompressedData();
			uncompressedData.uncompress(CompressionAlgorithm.DEFLATE);
			
			// write bytes to the disk using FileStream
			fileStream.writeBytes(uncompressedData, 0, fileDataChunk.length);
			//fileStream.writeBytes(fileDataChunk, 0, fileDataChunk.length);
			
			// buffering
			if(bufferDownloaded==false){
				if(event.bytesLoaded > defaultBufferSize){
					bufferDownloaded=true;
					dispatchEvent(new Event("bufferReady"));
				}
			}
		}
		
		private function downloadComplete(event:Event):void
		{
			fileStream.close();
			dispatchEvent(new Event(HttpDownloader.COMPLETE));
		}
		
		private function ioError(event:IOErrorEvent):void
		{
			Alert.show("ioError: "+event.text);
		}
	}
}