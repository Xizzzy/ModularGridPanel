package
{
	import com.probertson.utils.GZIPEncoder;
	import com.probertson.utils.GZIPFile;
	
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

	//import mx.events.CloseEvent;
	
	[Event(name="progress",type="flash.events.ProgressEvent")]
	[Event(name="bufferReady",type="flash.events.Event")]
	
	public class FileDownloader extends EventDispatcher
	{
		
		private var urlStream:URLStream;
		private var fileData:ByteArray;
		private var fileStream:FileStream;
		//private var file:File;
		public var file:File;
		
		private var urlFile:String;
		private var saveTo:String = "pattern/";
		
		private var bufferDownloaded:Boolean = false;
		
		public var defaultBufferSize:uint;
		
		public static const BUFFER_READY:String = "bufferReady";
		
		public static const COMPLETE:String = "complete";
		
		//[Bindable]
		
		public function FileDownloader(_urlFile:String, _saveTo:String=null, _defaultBufferSize:uint=50000)
		{
			urlFile = _urlFile;
			
			if(_saveTo == null){
				var pattern:RegExp = /[a-z0-9-]*\.[a-z]{1,3}$/i;
				saveTo += _urlFile.match(pattern)[0];
			}
			else {
				saveTo += _saveTo;
			}
			
			defaultBufferSize = _defaultBufferSize;
		}
		
		public function download():void
		{
			file = File.applicationStorageDirectory.resolvePath(saveTo);
			//file = new File("./"+saveTo);
			/*
			if(file.exists){
				Alert.show("File '"+saveTo+"' exists, rewrite?","File",Alert.YES|Alert.CANCEL,null,openFileCloseHandler);
				return;
			}
			*/
			if(file.exists){
				dispatchEvent(new Event(FileDownloader.COMPLETE));
			}
			
			openFileForWrite();
			startDownloadStream();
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
		public function stopDownload():void
		{
			urlStream.close();
			fileStream.close();
		}
		
		private function startDownloadStream():void
		{
			//trace("startDownloadStream");
			var req:URLRequest = new URLRequest(urlFile);
			var encoding:URLRequestHeader = new URLRequestHeader("Accept-Encoding", "gzip");
			var accept:URLRequestHeader = new URLRequestHeader("Accept", "image/x-photoshop-pat");
			
			req.requestHeaders.push(encoding, accept);
			req.method = URLRequestMethod.GET;
			req.userAgent = "Modular Grid Panel 0.3 pre";
			req.useCache = false;
			req.manageCookies = false;
			req.cacheResponse = false;
			
			urlStream = new URLStream();
			
			urlStream.addEventListener(ProgressEvent.PROGRESS, writeFile);
			urlStream.addEventListener(Event.COMPLETE, downloadComplete);
			urlStream.addEventListener(IOErrorEvent.IO_ERROR, ioError);
			
			urlStream.load(req);
			
			bufferDownloaded = false;
		}
		
		private function downloadComplete(event:Event):void
		{
			fileStream.close();
			dispatchEvent(new Event(FileDownloader.COMPLETE));
		}
		/*
		private function openFileCloseHandler(event:CloseEvent):void
		{
			if(event.detail==Alert.YES){
				openFileForWrite();
				startDownloadStream();
			}
		}
		*/
		private function openFileForWrite():void
		{
			fileStream = new FileStream();
			
			// WRITE = create new file
			fileStream.open(file, FileMode.WRITE);
		}
		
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
		
		private function ioError(event:IOErrorEvent):void
		{
			Alert.show("ioError: "+event.text);
		}
	}
}