package
{
	import com.adobe.csawlib.photoshop.Photoshop;
	import com.adobe.photoshop.Application;
	
	import mx.controls.Alert;

	public class PhotoshopApp
	{
		
		public function ModularGridPhotoshop():void
		{
			return;
		}
		
		public static function createDoc(baseline_height:Number, module_width:Number, module_baselines:Number, gutter_width:Number, guides:Boolean):void
		{
			//var app:Application = Photoshop.app;
			//app.documents.add(doc_width+"px", doc_height+"px");
			var fileDownloader:FileDownloader = new FileDownloader("http://grid.xizzzy.ru/pattern/"+baseline_height+"-"+module_width+"-"+module_baselines+"-"+gutter_width+"-photoshop.pat");
			//var fileDownloader:FileDownloader = new FileDownloader("http://xizzzy.ru/storage/chrome-tab/fun.png");
			fileDownloader.download();
			//var fileLocation:String = fileDownloader.getLocation();
			//Alert.show(fileLocation);
		}
	}
}