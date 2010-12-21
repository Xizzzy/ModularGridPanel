package hosts
{
	import com.adobe.csawlib.photoshop.Photoshop;
	import com.adobe.photoshop.*;
	
	//import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.EventDispatcher;
	import flash.events.IOErrorEvent;
	
	//import mx.controls.Alert;
	//import mx.core.Application;
	
	import utils.HttpDownloader;
	
	public class CreativeSuitePhotoshop extends EventDispatcher
	{
		/**
		 * @private
		 * application
		 */
		private var application:com.adobe.photoshop.Application = Photoshop.app;
		
		/**
		 * @private
		 * document
		 */
		private var document:Document;
		
		/**
		 * @private
		 * patterns
		 */
		//private var patternList:ActionList;
		
		private var patternIndex:Number;
		private var patternName:String;
		
		/**
		 * @private
		 * downloader
		 */
		public var downloader:HttpDownloader = new HttpDownloader();
		
		public var name:String = "photoshop";
		
		public function CreativeSuitePhotoshop()
		{
			return;
		}
		
		/**
		 * @public
		 * Create new document
		 */
		public function createDocument(width:int, height:int = 1000):void
		{
			document = application.documents.add(String(width) + "px", String(height) + "px", 72, null, NewDocumentMode.RGB, DocumentFill.TRANSPARENT);
		}
		
		/**
		 * @public
		 * Download and add pattern to presets
		 */
		public function addPattern (downloadUrl:String):void
		{
			downloader.addEventListener(Event.COMPLETE, addPatternCompleteHandler);
			downloader.addEventListener(IOErrorEvent.IO_ERROR, addPatternErrorHandler);
			downloader.load(downloadUrl);
		}
		
		/**
		 * @private
		 * Complete to download pattern
		 */
		private function addPatternCompleteHandler(event:Event):void
		{
			loadPatternToPresets();
			
			dispatchEvent(event);
			
			downloader.removeEventListener(Event.COMPLETE, addPatternCompleteHandler);
			downloader.removeEventListener(IOErrorEvent.IO_ERROR, addPatternErrorHandler);
		}
		
		/**
		 * @private
		 * Error download pattern
		 */
		private function addPatternErrorHandler(event:IOErrorEvent):void
		{
			dispatchEvent(event);
			
			downloader.removeEventListener(Event.COMPLETE, addPatternCompleteHandler);
			downloader.removeEventListener(IOErrorEvent.IO_ERROR, addPatternErrorHandler);
		}
		
		public function createGrid (downloadUrl:String, documentWidth:int):void
		{
			if (application.documents.length == 0) {
				createDocument(documentWidth);
			} else {
				document = application.activeDocument;
			}
			
			downloader.addEventListener(Event.COMPLETE, createGridCompleteHandler);
			downloader.addEventListener(IOErrorEvent.IO_ERROR, createGridErrorHandler);
			downloader.load(downloadUrl);
		}
		
		private function createGridCompleteHandler(event:Event):void{
			loadPatternToPresets();
			
			//Alert.show("name:"+patternName, "Complete", 4, mx.core.Application.application as Sprite);
			
			createPatternFillLayer(patternName, "Modular Grid");
			deletePatternByIndex(patternIndex);
			
			dispatchEvent(event);
			
			downloader.removeEventListener(Event.COMPLETE, createGridCompleteHandler);
			downloader.removeEventListener(IOErrorEvent.IO_ERROR, createGridErrorHandler);
		}
		
		private function createGridErrorHandler(event:IOErrorEvent):void
		{
			dispatchEvent(event);
			
			downloader.removeEventListener(Event.COMPLETE, createGridCompleteHandler);
			downloader.removeEventListener(IOErrorEvent.IO_ERROR, createGridErrorHandler);
		}
		
		private function cTID(s:String):Number { return application.charIDToTypeID(s); };
		private function sTID(s:String):Number { return application.stringIDToTypeID(s); };
		
		private function loadPatternToPresets():void{
			var desc:ActionDescriptor = new ActionDescriptor();
			var ref:ActionReference = new ActionReference();
			ref.putProperty( cTID("Prpr"), cTID("Ptrn") );
			ref.putEnumerated( cTID("capp"), cTID("Ordn"), cTID("Trgt") );
			desc.putReference( cTID("null"), ref );
			desc.putPath( cTID("T   "), downloader.file );
			desc.putBoolean( cTID("Appe"), true );
			application.executeAction( cTID("setd"), desc, DialogModes.NO );
			

			var ref1:ActionReference = new ActionReference();
			ref1.putEnumerated( cTID("capp"), cTID("Ordn"), cTID("Trgt"));
			
			var manager:ActionList = application.executeActionGet(ref1).getList(sTID("presetManager"));
			var patterns:Number = cTID("PttR");
			
			for (var i:int = 0; i < manager.count; i++) {
				if (manager.getObjectType(i) == patterns) {
					break;
				}
			}
			
			var patternList:ActionList = manager.getObjectValue(i).getList(cTID("Nm  "));
			
			patternIndex = patternList.count;
			patternName  = patternList.getString(patternIndex - 1);
		}
		
		/**
		 * @private
		 * Create content layer with pattern fill
		 */
		private function createPatternFillLayer(patternName:String, layerName:String):void
		{
			var desc:ActionDescriptor = new ActionDescriptor();
				var layerRef:ActionReference = new ActionReference();
				layerRef.putClass( sTID("contentLayer") );
			desc.putReference( cTID("null"), layerRef );
				var desc1:ActionDescriptor = new ActionDescriptor();
				desc1.putString( cTID("Nm  "), layerName ); // Layer Name
				desc1.putEnumerated( cTID("Clr "), cTID("Clr "), cTID("Rd  ") );
					var desc2:ActionDescriptor = new ActionDescriptor();
						var desc3:ActionDescriptor = new ActionDescriptor();
						desc3.putString( cTID("Nm  "), patternName ); // Pattern Name
					desc2.putObject( cTID("Ptrn"), cTID("Ptrn"), desc3 );
				desc1.putObject( cTID("Type"), sTID("patternLayer"), desc2 );
			desc.putObject( cTID("Usng"), sTID("contentLayer"), desc1 );
			application.executeAction( cTID("Mk  "), desc, DialogModes.NO );
		}
		
		/**
		 * @private
		 * Delete pattern by index from preset manager
		 */
		private function deletePatternByIndex(patternIndex:int):void
		{
			var desc:ActionDescriptor = new ActionDescriptor();
				var ref:ActionReference = new ActionReference();
				ref.putIndex( cTID("Ptrn"), patternIndex );
			desc.putReference( cTID("null"), ref );
			application.executeAction( cTID("Dlt "), desc, DialogModes.NO );
		}
		
		
		

		/*
		private function makeGuides():void
		{
			
			var defRulerUnits:Units = application.preferences.rulerUnits;
			application.preferences.rulerUnits = Units.PIXELS;
			var docWidth:Number = parseInt(docRef.width);
			var docHeight:Number = parseInt(docRef.height);
			application.preferences.rulerUnits = defRulerUnits;
			
			var guide:Guide;
			
			for(var i:Number = 0; i <= docWidth; i += gutterWidth){
				guide = docRef.guides.add(Direction.VERTICAL, i+" px");
				//guidesVertical.push(guide);
				i += moduleWidth;
				if(i > docWidth) continue;
				guide = docRef.guides.add(Direction.VERTICAL, i+" px");
				//guidesVertical.push(guide);
			}
			
			var moduleHeight:Number = baselineHeight * moduleBaselines;
			
			for(var i:Number = 0; i <= docHeight; i += baselineHeight){
				guide = docRef.guides.add(Direction.HORIZONTAL, i+" px");
				//guidesHorizontal.push(guide);
				
				i += moduleHeight;
				if(i > docHeight) continue;
				guide = docRef.guides.add(Direction.HORIZONTAL, i+" px");
				//guidesHorizontal.push(guide);
			}
			
		}
		*/
	}
}