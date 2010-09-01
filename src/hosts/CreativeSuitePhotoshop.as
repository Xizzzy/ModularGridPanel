package hosts
{
	//import com.adobe.csawlib.photoshop.Photoshop;
	//import com.adobe.photoshop.*;
	
	import flash.events.Event;
	
	import utils.HttpDownloader;

	public class CreativeSuitePhotoshop
	{
		//private var application:Application;
		//private var document:Document;
		private var documentWidth:int;
		
		private var baseline:int;
		private var gutter:int;
		private var moduleWidth:int;
		private var moduleHeight:int;
		
		private var patternName:String;
		
		private var downloadUrl:String = "http://grid.xizzzy.ru/pattern/";
		private var downloadUrlEnd:String = "-photoshop.pat";
		
		private var localPath:String = "pattern/"
		
		private var downloader:HttpDownloader = new HttpDownloader();
		
		public function CreativeSuitePhotoshop()
		{
			//application = Photoshop.app;
		}
		
		public function createDocument(width:int, height:int = 1000):void
		{
			documentWidth = width;
			//document = application.documents.add(String(width)+"px", String(height)+"px", 72, null, NewDocumentMode.RGB, DocumentFill.TRANSPARENT);
		}
		
		public function addPattern(baseline:int, gutter:int, moduleWidth:int, moduleHeight:int):void
		{
			this.baseline = baseline;
			this.gutter = gutter;
			this.moduleWidth = moduleWidth;
			this.moduleHeight = moduleHeight;
			
			var parametersLine:String = baseline+"-"+moduleWidth+"-"+moduleHeight+"-"+gutter;
			patternName = "ModularGrid ["+parametersLine+"]";
			
			downloader.load(downloadUrl+parametersLine+downloadUrlEnd, localPath+parametersLine+downloadUrlEnd);
			downloader.addEventListener(HttpDownloader.COMPLETE, loadCompleteHandler);
		}
		
		private function applyPattern():void
		{
			/*
			var idsetd:Number = application.charIDToTypeID( "setd" );
			var desc1:ActionDescriptor = new ActionDescriptor();
			var idnull:Number = application.charIDToTypeID( "null" );
			var ref1:ActionReference = new ActionReference();
			var idPrpr:Number = application.charIDToTypeID( "Prpr" );
			var idPtrn:Number = application.charIDToTypeID( "Ptrn" );
			ref1.putProperty( idPrpr, idPtrn );
			var idcapp:Number = application.charIDToTypeID( "capp" );
			var idOrdn:Number = application.charIDToTypeID( "Ordn" );
			var idTrgt:Number = application.charIDToTypeID( "Trgt" );
			ref1.putEnumerated( idcapp, idOrdn, idTrgt );
			desc1.putReference( idnull, ref1 );
			var idT:Number = application.charIDToTypeID( "T   " );
			desc1.putPath( idT, downloader.file ); // file
			var idAppe:Number = application.charIDToTypeID( "Appe" );
			desc1.putBoolean( idAppe, true );
			application.executeAction( idsetd, desc1, DialogModes.NO );
			
			var idMk:Number = application.charIDToTypeID( "Mk  " );
			var desc5:ActionDescriptor = new ActionDescriptor();
			//var idnull:Number = application.charIDToTypeID( "null" );
			var ref3:ActionReference = new ActionReference();
			var idcontentLayer:Number = application.stringIDToTypeID( "contentLayer" );
			ref3.putClass( idcontentLayer );
			desc5.putReference( idnull, ref3 );
			var idUsng:Number = application.charIDToTypeID( "Usng" );
			var desc6:ActionDescriptor = new ActionDescriptor();
			var idType:Number = application.charIDToTypeID( "Type" );
			var desc7:ActionDescriptor = new ActionDescriptor();
			//var idPtrn:Number = application.charIDToTypeID( "Ptrn" );
			var desc8:ActionDescriptor = new ActionDescriptor();
			var idNm:Number = application.charIDToTypeID( "Nm  " );
			desc8.putString( idNm, patternName );
			//var idIdnt:Number = application.charIDToTypeID( "Idnt" );
			//desc8.putString( idIdnt, "8d050f02-7698-f446-0e64-fa0eb5e9faa6" );
			//var idPtrn:Number = application.charIDToTypeID( "Ptrn" );
			desc7.putObject( idPtrn, idPtrn, desc8 );
			var idpatternLayer:Number = application.stringIDToTypeID( "patternLayer" );
			desc6.putObject( idType, idpatternLayer, desc7 );
			//var idcontentLayer:Number = application.stringIDToTypeID( "contentLayer" );
			desc5.putObject( idUsng, idcontentLayer, desc6 );
			application.executeAction( idMk, desc5, DialogModes.NO );
			/*
			
			/*
			var idDlt:Number = application.charIDToTypeID( "Dlt " );
			var desc8:ActionDescriptor = new ActionDescriptor();
			var idnull:Number = application.charIDToTypeID( "null" );
			var list1:ActionList = new ActionList();
			var ref2:ActionReference = new ActionReference();
			var idPtrn:Number = application.charIDToTypeID( "Ptrn" );
			//ref2.putIndex( idPtrn, 2 );
			ref2.putName( idPtrn, patternName );
			list1.putReference( ref2 );
			desc8.putList( idnull, list1 );
			application.executeAction( idDlt, desc8, DialogModes.NO );
			*/
		}
		
		public function createGrid (baseline:int, gutter:int, moduleWidth:int, moduleHeight:int, documentWidth:int):void
		{
			/*
			if (application.documents.length == 0) {
				createDocument(documentWidth);
			} else {
				document = application.activeDocument;
				documentWidth = parseInt(document.width);
			}
			*/
			addPattern(baseline, gutter, moduleWidth, moduleHeight);
		}
		
		private function loadCompleteHandler(event:Event):void
		{
			applyPattern();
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