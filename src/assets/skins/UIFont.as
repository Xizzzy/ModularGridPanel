package assets.skins
{
	import flash.system.*;
	
	public class UIFont extends Object
	{
		public static const UI_FONT_MACOS_DEFAULT:String = "Lucida Grande";
		public static const UI_FONT_WIN_VISTA:String = "Segoe UI";
		public static const UI_FONT_WIN_DEFAULT:String = "Tahoma";
		public static const UI_FONT_MACOS:String = "Lucida Grande";
		public static const UI_FONT_WINXP:String = "Tahoma";
		
		public function UIFont()
		{
			return;
		}
		
		public static function getFont() : String
		{
			var font:String = null;
			var os:* = Capabilities.os;
			switch(os)
			{
				case "Windows XP":
				{
					font = UI_FONT_WINXP;
					break;
				}
				case "Windows Vista":
				{
					font = UI_FONT_WIN_VISTA;
					break;
				}
				case "Mac OS":
				{
					font = UI_FONT_MACOS;
					break;
				}
				default:
				{
					if (os.indexOf("Windows") != -1)
					{
						font = UI_FONT_WIN_DEFAULT;
					}
					else if (os.indexOf("Mac") != -1)
					{
						font = UI_FONT_MACOS_DEFAULT;
					}
					else
					{
						trace("default swf font");
					}
					break;
				}
			}
			return font;
		}
	}
}
