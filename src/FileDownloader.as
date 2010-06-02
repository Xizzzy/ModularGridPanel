package
{
	import flash.events.Event;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	import flash.events.ProgressEvent;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.net.URLRequest;
	import flash.net.URLStream;
	import flash.utils.ByteArray;
	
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
			
			// write bytes to the disk using FileStream
			fileStream.writeBytes(fileDataChunk, 0, fileDataChunk.length);
			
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
	
	/*
	public var fs:FileStream
	public var stream:URLStream
	
	private var _output:Boolean = false
	
	public function init(){
		stream = new URLStream()
		
		stream.addEventListener(ProgressEvent.PROGRESS, _dlProgressHandler);
		stream.addEventListener(Event.COMPLETE, _dlCompleteHandler);
		stream.addEventListener(Event.OPEN, _dlStartHandler)
		
		fs = new FileStream();
		fs.addEventListener(OutputProgressEvent.OUTPUT_PROGRESS, _writeProgressHandler)
	}
	public function startDownload(url:String):void{
		fs.openAsync(lfile, FileMode.APPEND)
		_output = false
		stream.load(new URLRequest(url))
	}
	public function downloadComplete():void{
		var fileData:ByteArray = new ByteArray();
		stream.readBytes(fileData,0,stream.bytesAvailable);
		fs.writeBytes(fileData,0,fileData.length);
		fs.close();
	}
	public function writeToDisk():void{
		_output = false
		var fileData:ByteArray = new ByteArray();
		stream.readBytes(fileData,0,stream.bytesAvailable);
		fs.writeBytes(fileData,0,fileData.length);
	}
	private function _dlProgressHandler(evt:ProgressEvent):void{
		if(_output){
			writeToDisk()
		}
	}
	private function _dlCompleteHandler(evt:Event):void{
		downloadComplete()
	}
	private function _dlStartHandler(evt:Event):void{
		_output = true
	}
	private function _writeProgressHandler(evt:OutputProgressEvent):void{
		_output = true
	}
	*/
}