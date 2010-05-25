package
{
	import com.adobe.csawlib.photoshop.Photoshop;
	import com.adobe.photoshop.*;
	
	import flash.events.Event;
	
	import mx.controls.Alert;

	public class PhotoshopApp
	{
		
		private var app:Application;
		private var fileDownloader:FileDownloader;
		
		private var baselineHeight:Number;
		private var moduleWidth:Number;
		private var moduleBaselines:Number;
		private var gutterWidth:Number;
		private var guides:Boolean;
		
		private var patternName:String;
		
		public function PhotoshopApp(){
			app = Photoshop.app;
			return;
		}
		
		public function createDoc(_baselineHeight:Number, _moduleWidth:Number, _moduleBaselines:Number, _gutterWidth:Number, _guides:Boolean):void
		{
			baselineHeight = _baselineHeight;
			moduleWidth = _moduleWidth;
			moduleBaselines = _moduleBaselines;
			gutterWidth = _gutterWidth;
			guides = _guides;
			
			patternName = "ModularGrid ["+baselineHeight+"-"+moduleWidth+"-"+moduleBaselines+"-"+gutterWidth+"]";
			
			app.documents.add("1000px", "1000px", 72, null, NewDocumentMode.RGB, DocumentFill.TRANSPARENT);
			
			fileDownloader = new FileDownloader("http://grid.lh/pattern/"+baselineHeight+"-"+moduleWidth+"-"+moduleBaselines+"-"+gutterWidth+"-photoshop.pat");
			fileDownloader.download();
			fileDownloader.addEventListener(FileDownloader.COMPLETE, applyPattern);
			
			return;
		}
		
		private function applyPattern(event:Event):void
		{
			var idsetd:Number = app.charIDToTypeID( "setd" );
			var desc1:ActionDescriptor = new ActionDescriptor();
			var idnull:Number = app.charIDToTypeID( "null" );
			var ref1:ActionReference = new ActionReference();
			var idPrpr:Number = app.charIDToTypeID( "Prpr" );
			var idPtrn:Number = app.charIDToTypeID( "Ptrn" );
			ref1.putProperty( idPrpr, idPtrn );
			var idcapp:Number = app.charIDToTypeID( "capp" );
			var idOrdn:Number = app.charIDToTypeID( "Ordn" );
			var idTrgt:Number = app.charIDToTypeID( "Trgt" );
			ref1.putEnumerated( idcapp, idOrdn, idTrgt );
			desc1.putReference( idnull, ref1 );
			var idT:Number = app.charIDToTypeID( "T   " );
			desc1.putPath( idT, fileDownloader.file ); // file
			var idAppe:Number = app.charIDToTypeID( "Appe" );
			desc1.putBoolean( idAppe, true );
			app.executeAction( idsetd, desc1, DialogModes.NO );
			
			var idMk:Number = app.charIDToTypeID( "Mk  " );
			var desc5:ActionDescriptor = new ActionDescriptor();
			//var idnull:Number = app.charIDToTypeID( "null" );
			var ref3:ActionReference = new ActionReference();
			var idcontentLayer:Number = app.stringIDToTypeID( "contentLayer" );
			ref3.putClass( idcontentLayer );
			desc5.putReference( idnull, ref3 );
			var idUsng:Number = app.charIDToTypeID( "Usng" );
			var desc6:ActionDescriptor = new ActionDescriptor();
			var idType:Number = app.charIDToTypeID( "Type" );
			var desc7:ActionDescriptor = new ActionDescriptor();
			//var idPtrn:Number = app.charIDToTypeID( "Ptrn" );
			var desc8:ActionDescriptor = new ActionDescriptor();
			var idNm:Number = app.charIDToTypeID( "Nm  " );
			desc8.putString( idNm, patternName );
			//var idIdnt:Number = app.charIDToTypeID( "Idnt" );
			//desc8.putString( idIdnt, "8d050f02-7698-f446-0e64-fa0eb5e9faa6" );
			//var idPtrn:Number = app.charIDToTypeID( "Ptrn" );
			desc7.putObject( idPtrn, idPtrn, desc8 );
			var idpatternLayer:Number = app.stringIDToTypeID( "patternLayer" );
			desc6.putObject( idType, idpatternLayer, desc7 );
			//var idcontentLayer:Number = app.stringIDToTypeID( "contentLayer" );
			desc5.putObject( idUsng, idcontentLayer, desc6 );
			app.executeAction( idMk, desc5, DialogModes.NO );
			
			var idDlt:Number = app.charIDToTypeID( "Dlt " );
			var desc8:ActionDescriptor = new ActionDescriptor();
			var idnull:Number = app.charIDToTypeID( "null" );
			var list1:ActionList = new ActionList();
			var ref2:ActionReference = new ActionReference();
			var idPtrn:Number = app.charIDToTypeID( "Ptrn" );
			//ref2.putIndex( idPtrn, 2 );
			ref2.putName( idPtrn, patternName );
			list1.putReference( ref2 );
			desc8.putList( idnull, list1 );
			app.executeAction( idDlt, desc8, DialogModes.NO );
		}
	}
}