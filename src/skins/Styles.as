package skins
{
	import flash.system.*;
	
	public class Styles extends Object
	{
		public static const UI_FONT_MACOS_DEFAULT:String = "Lucida Grande";
		public static const UI_FONT_WIN_VISTA:String = "Segoe UI";
		public static const UI_FONT_WIN_DEFAULT:String = "Tahoma";
		public static const UI_FONT_MACOS:String = "Lucida Grande";
		public static const UI_FONT_WINXP:String = "Tahoma";
		
		public function Styles()
		{
			return;
		}// end function
		
		public static function getFont() : String
		{
			var _loc_1:String = null;
			var _loc_2:* = Capabilities.os;
			switch(_loc_2)
			{
				case "Windows XP":
				{
					_loc_1 = UI_FONT_WINXP;
					break;
				}
				case "Windows Vista":
				{
					_loc_1 = UI_FONT_WIN_VISTA;
					break;
				}
				case "Mac OS":
				{
					_loc_1 = UI_FONT_MACOS;
					break;
				}
				default:
				{
					if (_loc_2.indexOf("Windows") != -1)
					{
						_loc_1 = UI_FONT_WIN_DEFAULT;
					}
					else if (_loc_2.indexOf("Mac") != -1)
					{
						_loc_1 = UI_FONT_MACOS_DEFAULT;
					}
					else
					{
						trace("WARNING: kuler Fonts have been set to SWF default");
					}
					break;
				}
			}
			return _loc_1;
		}// end function
		
	}
}
