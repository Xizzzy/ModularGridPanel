package controls
{
	
	import events.NumericSliderEvent;
	
	import flash.display.DisplayObject;
	import flash.events.Event;
	import flash.events.FocusEvent;
	import flash.events.KeyboardEvent;
	import flash.events.MouseEvent;
	import flash.events.TextEvent;
	import flash.text.TextField;
	import flash.text.TextLineMetrics;
	import flash.ui.Keyboard;
	
	import mx.controls.Label;
	import mx.controls.TextInput;
	import mx.controls.listClasses.BaseListData;
	import mx.controls.listClasses.IDropInListItemRenderer;
	import mx.controls.listClasses.IListItemRenderer;
	import mx.core.FlexVersion;
	import mx.core.IDataRenderer;
	import mx.core.IFlexDisplayObject;
	import mx.core.IIMESupport;
	import mx.core.UIComponent;
	import mx.core.UITextField;
	import mx.core.mx_internal;
	import mx.events.FlexEvent;
	import mx.managers.CursorManager;
	import mx.managers.CursorManagerPriority;
	import mx.managers.IFocusManager;
	import mx.managers.IFocusManagerComponent;
	import mx.managers.SystemManager;
	import mx.styles.StyleProxy;
	
	use namespace mx_internal;
	
	//--------------------------------------
	//  Events
	//--------------------------------------
	
	/**
	 *  Dispatched when the value of the NumericSlider control changes
	 *  as a result of user interaction.
	 *
	 *  @eventType mx.events.NumericSliderEvent.CHANGE
	 */
	[Event(name="change", type="mx.events.NumericSliderEvent")]
	
	/**
	 *  Dispatched when the <code>data</code> property changes.
	 *
	 *  <p>When you use a component as an item renderer,
	 *  the <code>data</code> property contains the data to display.
	 *  You can listen for this event and update the component
	 *  when the <code>data</code> property changes.</p>
	 * 
	 *  @eventType mx.events.FlexEvent.DATA_CHANGE
	 */
	[Event(name="dataChange", type="mx.events.FlexEvent")]
	
	//--------------------------------------
	//  Styles
	//--------------------------------------
	/*
	[Style(name="focusAlpha", type="Number", inherit="no")]
	[Style(name="labelAlign", type="String", inherit="no")]
	*/
	
	//--------------------------------------
	//  Other metadata
	//--------------------------------------
	
	[DefaultBindingProperty(source="value", destination="value")]
	
	[DefaultTriggerEvent("change")]
	
	/**
	 *  The NumericSlider control lets the user select
	 *  a number from an ordered set.
	 *  The NumericSlider control consists of a single-line
	 *  input text field and a pair of arrow buttons
	 *  for stepping through the possible values.
	 *  The Up Arrow and Down Arrow keys also cycle through the values.
	 *
	 *  <p>The NumericSlider control has the following default characteristics:</p>
	 *     <table class="innertable">
	 *        <tr>
	 *           <th>Characteristic</th>
	 *           <th>Description</th>
	 *        </tr>
	 *        <tr>
	 *           <td>Default size</td>
	 *           <td>Wide enough to display the maximum number of digits used by the control</td>
	 *        </tr>
	 *        <tr>
	 *           <td>Minimum size</td>
	 *           <td>Based on the size of the text.</td>
	 *        </tr>
	 *        <tr>
	 *           <td>Maximum size</td>
	 *           <td>Undefined</td>
	 *        </tr>
	 *     </table>
	 *
	 *  @mxml
	 *
	 *  The <code>&lt;mx:NumericSlider&gt;</code> tag inherits all of the tag
	 *  attributes of its superclass, and adds the following tag attributes:
	 *
	 *  <pre>
	 *  &lt;mx:NumericSlider
	 *    <strong>Properties</strong>
	 *    imeMode="null"
	 *    maxChars="10"
	 *    maximum="10"
	 *    minimum="0"
	 *    stepSize="1"
	 *    value="0"
	 *  
	 *    <strong>Styles</strong>
	 *    backgroundAlpha="1.0"
	 *    backgroundColor="undefined"
	 *    backgroundImage="undefined"
	 *    backgroundSize="auto"
	 *    borderColor="0xAAB3B3"
	 *    borderSides="left top right bottom"
	 *    borderSkin="HaloBorder"
	 *    borderStyle="inset"
	 *    borderThickness="1"
	 *    color="0x0B333C"
	 *    cornerRadius="0"
	 *    disabledColor="0xAAB3B3"
	 *    disabledIconColor="0x999999"
	 *    dropShadowEnabled="false"
	 *    dropShadowColor="0x000000"
	 *    focusAlpha="0.5"
	 *    focusRoundedCorners="tl tr bl br"
	 *    fontAntiAliasType="advanced"
	 *    fontFamily="Verdana"
	 *    fontGridFitType="pixel"
	 *    fontSharpness="0"
	 *    fontSize="10"
	 *    fontStyle="normal|italic"
	 *    fontThickness="0"
	 *    fontWeight="normal|bold"
	 *    highlightAlphas="[0.3,0.0]"
	 *    iconColor="0x111111"
	 *    leading="2"
	 *    paddingLeft="0"
	 *    paddingRight="0"
	 *    shadowDirection="center"
	 *    shadowDistance="2"
	 *    textAlign="left|center|right"
	 *    textDecoration="none|underline"
	 *    textIndent="0"
	 *  
	 *    <strong>Events</strong>
	 *    change="<i>No default</i>"
	 *    dataChange="<i>No default</i>"
	 *  /&gt;
	 *  </pre>
	 *
	 *  @includeExample examples/NumericSliderExample.mxml
	 *
	 */
	public class NumericSlider extends UIComponent
		implements IDataRenderer, IDropInListItemRenderer,
		IFocusManagerComponent, IIMESupport,
		IListItemRenderer
	{
		
		//--------------------------------------------------------------------------
		//
		//  Constructor
		//
		//--------------------------------------------------------------------------
		
		/**
		 *  Constructor.
		 */
		public function NumericSlider()
		{
			super();
			tabChildren = false;
		}
		
		
		[Embed(source="assets/cursors/slider_over.png")]
		[Bindable]
		private var sliderCursor:Class;
		
		private var sliderCursorId:int;
		
		private var sliderCursorKeep:Boolean = false;
		
		private var sliderCursorOut:Boolean = true;
		
		//--------------------------------------------------------------------------
		//
		//  Variables
		//
		//--------------------------------------------------------------------------
		
		/**
		 *  @private
		 */
		private var inputField:TextInput;
		
		/**
		 *  @private
		 */
		private var labelField:Label;
		
		/**
		 *  @private
		 *  Flag that will block default data/listData behavior
		 */
		private var valueSet:Boolean;
		
		//--------------------------------------------------------------------------
		//
		//  Overridden properties
		//
		//--------------------------------------------------------------------------
		
		//----------------------------------
		//  baselinePosition
		//----------------------------------
		
		/**
		 *  @private
		 *  The baselinePosition of a NumericSlider is calculated
		 *  for its inputField.
		 */
		override public function get baselinePosition():Number
		{
			if (FlexVersion.compatibilityVersion < FlexVersion.VERSION_3_0)
				return inputField ? inputField.baselinePosition : NaN;
			
			if (!validateBaselinePosition())
				return NaN;
			
			return inputField.y + inputField.baselinePosition;
		}
		
		//----------------------------------
		//  enabled
		//----------------------------------
		
		/**
		 *  @private
		 */
		private var enabledChanged:Boolean = false;
		
		[Inspectable(category="General", enumeration="true,false", defaultValue="true")]
		
		/**
		 *  @private
		 */
		override public function set enabled(value:Boolean):void
		{
			super.enabled = value;
			enabledChanged = true;
			
			invalidateProperties();
		}
		
		/**
		 *  @private
		 */
		override public function get enabled():Boolean
		{
			return super.enabled;
		}
		
		//----------------------------------
		//  tabIndex
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the tabIndex property.
		 */
		private var _tabIndex:int = -1;
		
		/**
		 *  @private
		 */
		private var tabIndexChanged:Boolean = false;
		
		/**
		 *  @private
		 *  Tab order in which the control receives the focus when navigating
		 *  with the Tab key.
		 *
		 *  @default -1
		 *  @tiptext tabIndex of the component
		 *  @helpid 3198
		 */
		override public function get tabIndex():int
		{
			return _tabIndex;
		}
		
		/**
		 *  @private
		 */
		override public function set tabIndex(value:int):void
		{
			if (value == _tabIndex)
				return;
			
			_tabIndex = value;
			tabIndexChanged = true;
			
			invalidateProperties();
		}
		
		
		//--------------------------------------------------------------------------
		//
		//  Properties
		//
		//--------------------------------------------------------------------------
		
		//----------------------------------
		//  data
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the data property.
		 */
		private var _data:Object;
		
		[Bindable("dataChange")]
		[Inspectable(environment="none")]
		
		/**
		 *  The <code>data</code> property lets you pass a value to the component
		 *  when you use it in an item renderer or item editor.
		 *  You typically use data binding to bind a field of the <code>data</code>
		 *  property to a property of this component.
		 *
		 *  <p>When you use the control as a drop-in item renderer or drop-in
		 *  item editor, Flex automatically writes the current value of the item
		 *  to the <code>value</code> property of this control.</p>
		 *
		 *  @default null
		 *  @see mx.core.IDataRenderer
		 */
		public function get data():Object
		{
			if (!_listData)
				data = this.value;
			
			return _data;
		}
		
		/**
		 *  @private
		 */
		public function set data(value:Object):void
		{
			_data = value;
			
			if (!valueSet)
			{
				this.value = _listData ? parseFloat(_listData.label) : Number(_data);
				valueSet = false;
			}
			
			dispatchEvent(new FlexEvent(FlexEvent.DATA_CHANGE));
		}
		
		//----------------------------------
		//  imeMode
		//----------------------------------
		
		/**
		 *  @private
		 */
		private var _imeMode:String = null;
		
		[Inspectable(defaultValue="")]
		
		/**
		 *  Specifies the IME (Input Method Editor) mode.
		 *  The IME enables users to enter text in Chinese, Japanese, and Korean.
		 *  Flex sets the specified IME mode when the control gets the focus
		 *  and sets it back to previous value when the control loses the focus.
		 *
		 * <p>The flash.system.IMEConversionMode class defines constants for the
		 *  valid values for this property.
		 *  You can also specify <code>null</code> to specify no IME.</p>
		 *
		 *  @see flash.system.IMEConversionMode
		 *
		 *  @default null
		 */
		public function get imeMode():String
		{
			return _imeMode;
		}
		
		/**
		 *  @private
		 */
		public function set imeMode(value:String):void
		{
			_imeMode = value;
			
			if (inputField)
				inputField.imeMode = _imeMode;
		}
		
		//----------------------------------
		//  inputFieldStyleFilters
		//----------------------------------
		
		/**
		 *  Set of styles to pass from the NumericSlider to the input field.
		 *  @see mx.styles.StyleProxy
		 */
		protected function get inputFieldStyleFilters():Object
		{
			return _inputFieldStyleFilters;
		}
		
		private static var _inputFieldStyleFilters:Object = 
			{
				"backgroundAlpha" : "backgroundAlpha",
				"backgroundColor" : "backgroundColor",
				"backgroundImage" : "backgroundImage",
				"backgroundDisabledColor" : "backgroundDisabledColor",
				"backgroundSize" : "backgroundSize",
				"borderAlpha" : "borderAlpha", 
				"borderColor" : "borderColor",
				"borderSides" : "borderSides", 
				"borderSkin" : "borderSkin",
				"borderStyle" : "borderStyle",
				"borderThickness" : "borderThickness",
				"dropShadowColor" : "dropShadowColor",
				"dropShadowEnabled" : "dropShadowEnabled",
				"embedFonts" : "embedFonts",
				"focusAlpha" : "focusAlpha",
				"focusBlendMode" : "focusBlendMode",
				"focusRoundedCorners" : "focusRoundedCorners", 
				"focusThickness" : "focusThickness",
				"paddingLeft" : "paddingLeft", 
				"paddingRight" : "paddingRight",
				"shadowDirection" : "shadowDirection",
				"shadowDistance" : "shadowDistance",
				"textDecoration" : "textDecoration"
			}; 
		
		//----------------------------------
		//  labelStyleFilters
		//----------------------------------
		
		/**
		 *  Set of styles to pass from the NumericSlider to the input field.
		 *  @see mx.styles.StyleProxy
		 */
		protected function get labelStyleFilters():Object
		{
			return _labelStyleFilters;
		}
		
		private static var _labelStyleFilters:Object = 
			{
				"backgroundAlpha" : "backgroundAlpha",
				"backgroundColor" : "backgroundColor",
				"backgroundImage" : "backgroundImage",
				"backgroundDisabledColor" : "backgroundDisabledColor",
				"backgroundSize" : "backgroundSize",
				"borderAlpha" : "borderAlpha", 
				"borderColor" : "borderColor",
				"borderSides" : "borderSides", 
				"borderSkin" : "borderSkin",
				"borderStyle" : "borderStyle",
				"borderThickness" : "borderThickness",
				"dropShadowColor" : "dropShadowColor",
				"dropShadowEnabled" : "dropShadowEnabled",
				"embedFonts" : "embedFonts",
				"focusAlpha" : "focusAlpha",
				"focusBlendMode" : "focusBlendMode",
				"focusRoundedCorners" : "focusRoundedCorners", 
				"focusThickness" : "focusThickness",
				"paddingLeft" : "paddingLeft", 
				"paddingRight" : "paddingRight",
				"shadowDirection" : "shadowDirection",
				"shadowDistance" : "shadowDistance",
				"textDecoration" : "textDecoration"
			}; 
		
		//----------------------------------
		//  listData
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the listData property.
		 */
		private var _listData:BaseListData;
		
		[Bindable("dataChange")]
		[Inspectable(environment="none")]
		
		/**
		 *  When a component is used as a drop-in item renderer or drop-in
		 *  item editor, Flex initializes the <code>listData</code> property
		 *  of the component with the appropriate data from the List control.
		 *  The component can then use the <code>listData</code> property
		 *  to initialize the <code>data</code> property of the drop-in
		 *  item renderer or drop-in item editor.
		 *
		 *  <p>You do not set this property in MXML or ActionScript;
		 *  Flex sets it when the component is used as a drop-in item renderer
		 *  or drop-in item editor.</p>
		 *
		 *  @default null
		 *  @see mx.controls.listClasses.IDropInListItemRenderer
		 */
		public function get listData():BaseListData
		{
			return _listData;
		}
		
		/**
		 *  @private
		 */
		public function set listData(value:BaseListData):void
		{
			_listData = value;
		}
		
		//----------------------------------
		//  maxChars
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the maxChars property.
		 */
		private var _maxChars:int = 0;
		
		/**
		 *  @private
		 */
		private var maxCharsChanged:Boolean = false;
		
		[Bindable("maxCharsChanged")]
		
		/**
		 *  The maximum number of characters that can be entered in the field.
		 *  A value of 0 means that any number of characters can be entered.
		 *
		 *  @default 0
		 */
		public function get maxChars():int
		{
			return _maxChars;
		}
		
		public function set maxChars(value:int):void
		{
			if (value == _maxChars)
				return;
			
			_maxChars = value;
			maxCharsChanged = true;
			
			invalidateProperties();
			
			dispatchEvent(new Event("maxCharsChanged"));
		}
		
		//----------------------------------
		//  maximum
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for maximum property.
		 */
		private var _maximum:Number = 10;
		
		[Bindable("maximumChanged")]
		[Inspectable(category="General", defaultValue="10")]
		
		/**
		 *  Maximum value of the NumericSlider.
		 *  The maximum can be any number, including a fractional value.
		 *
		 *  @default 10
		 */
		public function get maximum():Number
		{
			return _maximum;
		}
		
		public function set maximum(value:Number):void
		{
			_maximum = value;
			
			// To validate the value as min/max/stepsize has changed.
			if (!valueChanged)
			{
				this.value = this.value;
				valueSet = false;
			}
			
			dispatchEvent(new Event("maximumChanged"));
		}
		
		//----------------------------------
		//  minimum
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for minimum property.
		 */
		private var _minimum:Number = 0;
		
		[Bindable("minimumChanged")]
		[Inspectable(category="General", defaultValue="0")]
		
		/**
		 *  Minimum value of the NumericSlider.
		 *  The minimum can be any number, including a fractional value.
		 *
		 *  @default 0
		 */
		public function get minimum():Number
		{
			return _minimum;
		}
		
		public function set minimum(value:Number):void
		{
			_minimum = value;
			
			// To validate the value as min/max/stepsize has changed.
			if (!valueChanged)
			{
				this.value = this.value;
				valueSet = false;
			}
			
			dispatchEvent(new Event("minimumChanged"));
		}
		
		//----------------------------------
		//  nextValue
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the nextValue property.
		 */
		private var _nextValue:Number = 0;
		
		/**
		 *  The value that is one step larger than the current <code>value</code>
		 *  property and not greater than the <code>maximum</code> property value.
		 */
		public function get nextValue():Number
		{
			if (checkRange(value + stepSize))
				_nextValue = value + stepSize;
			
			return _nextValue;
		}
		
		//----------------------------------
		//  previousValue
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the previousValue property.
		 */
		private var _previousValue:Number = 0;
		
		/**
		 *  The value that is one step smaller than the current <code>value</code>
		 *  property and not smaller than the <code>maximum</code> property value.
		 */
		public function get previousValue():Number
		{
			if (checkRange(_value - stepSize))
				_previousValue = value - stepSize;
			
			return _previousValue;
		}
		
		//----------------------------------
		//  stepSize
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the stepSize property.
		 */
		private var _stepSize:Number = 1;
		
		[Bindable("stepSizeChanged")]
		[Inspectable(category="General", defaultValue="1")]
		
		/**
		 *  Non-zero unit of change between values.
		 *  The <code>value</code> property must be a multiple of this number.
		 *
		 *  @default 1
		 */
		public function get stepSize():Number
		{
			return _stepSize;
		}
		
		/**
		 *  @private
		 */
		public function set stepSize(value:Number):void
		{
			_stepSize = value;
			
			// To validate the value as min/max/stepsize has changed.
			if (!valueChanged)
			{
				this.value = this.value;
				valueSet = false;
			}
			
			dispatchEvent(new Event("stepSizeChanged"));
		}
		
		//----------------------------------
		//  value
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for the value property.
		 */
		private var _value:Number = 0;
		
		/**
		 *  @private
		 *  stored value for slider calculation.
		 */
		private var storedValue:Number = 0;
		
		/**
		 *  @private
		 *  last value we send CHANGE for.
		 *  _value will hold uncommitted values as well
		 */
		private var lastValue:Number = 0;
		
		/**
		 *  @private
		 *  Holds the value of the value property
		 *  until it is committed in commitProperties().
		 */
		private var proposedValue:Number = 0;
		
		/**
		 *  @private
		 *  Keeps track of whether we need to update
		 *  the value in commitProperties().
		 */
		private var valueChanged:Boolean = false;
		
		[Bindable("change")]
		[Bindable("valueCommit")]
		[Inspectable(category="General", defaultValue="0")]
		
		/**
		 *  Current value displayed in the text area of the NumericSlider control.
		 *  If a user enters number that is not a multiple of the
		 *  <code>stepSize</code> property or is not in the range
		 *  between the <code>maximum</code> and <code>minimum</code> properties,
		 *  this property is set to the closest valid value.
		 *
		 *  @default 0
		 */
		public function get value():Number
		{
			return valueChanged ? proposedValue : _value;
		}
		
		/**
		 *  @private
		 */
		public function set value(value:Number):void
		{
			valueSet = true;
			
			proposedValue = value;
			valueChanged = true;
			
			invalidateProperties();
			invalidateSize();
		}
		
		//----------------------------------
		//  label
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for label property.
		 */
		private var _label:String = "";
		
		private var labelChanged:Boolean = false;
		
		[Bindable("labelChanged")]
		
		/**
		 *  Label of the NumericSlider.
		 */
		public function get label():String
		{
			return _label;
		}
		
		public function set label(value:String):void
		{
			_label = value;
			
			invalidateProperties();
			invalidateSize();
			labelChanged = true;
			
			//dispatchEvent(new Event("labelChanged"));
		}
		
		//----------------------------------
		//  particle
		//----------------------------------
		
		/**
		 *  @private
		 *  Storage for particle property.
		 */
		private var _particle:String = "";
		
		private var particleChanged:Boolean = false;
		
		[Bindable("particleChanged")]
		
		/**
		 *  Label of the NumericSlider.
		 */
		public function get particle():String
		{
			return _particle;
		}
		
		public function set particle(value:String):void
		{
			_particle = value;
			
			invalidateProperties();
			invalidateSize();
			particleChanged = true;
		}
		
		/**
		 * 	@private
		 * 	Storage cursor X position
		 */
		
		private var regX:Number;
		
		//--------------------------------------------------------------------------
		//
		//  Overridden methods
		//
		//--------------------------------------------------------------------------
		
		/**
		 *  @private
		 */
		override protected function createChildren():void
		{
			super.createChildren();
			
			if (!inputField)
			{
				inputField = new TextInput();
				
				inputField.styleName = new StyleProxy(this, inputFieldStyleFilters);
				inputField.focusEnabled = true;
				
				// restrict to numbers - dashes - commas - decimals
				//inputField.restrict = (_particle != "") ? _particle + "\\0-9\\-" : "0-9\\-";
				inputField.restrict = "0-9\\-";
				
				inputField.text = (_particle != "") ? String(_value) + " " + _particle : String(_value);
				
				inputField.maxChars = _maxChars;
				inputField.parentDrawsFocus = false;
				inputField.imeMode = _imeMode;
				
				inputField.addEventListener(Event.CHANGE, inputField_changeHandler);
				inputField.addEventListener(FocusEvent.FOCUS_IN, inputField_focusInHandler);
				inputField.addEventListener(FocusEvent.FOCUS_OUT, inputField_focusOutHandler);
				inputField.addEventListener(KeyboardEvent.KEY_DOWN, inputField_keyDownHandler);
				
				inputField.addEventListener(MouseEvent.MOUSE_OVER, inputField_mouseOverHandler);
				inputField.addEventListener(MouseEvent.MOUSE_OUT, inputField_mouseOutHandler);
				inputField.addEventListener(MouseEvent.MOUSE_UP, inputField_mouseOutHandler);
				
				addChild(inputField);
			}
			
			if (!labelField)
			{       
				labelField = new Label();
				labelField.styleName = new StyleProxy(this, labelStyleFilters);
				
				labelField.text = _label;
				
				labelField.focusEnabled = false;
				
				if(super.enabled){
					labelField.addEventListener(MouseEvent.MOUSE_DOWN, labelField_mouseDownHandler);
					labelField.addEventListener(MouseEvent.MOUSE_OVER, labelField_mouseOverHandler);
					labelField.addEventListener(MouseEvent.MOUSE_OUT, labelField_mouseOutHandler);
				}
				
				addChild(labelField);
			}
		}
		
		/**
		 *  @private
		 */
		override protected function commitProperties():void
		{
			super.commitProperties();
			
			if (maxCharsChanged)
			{
				maxCharsChanged = false;
				inputField.maxChars = _maxChars;
			}
			
			if (valueChanged)
			{
				valueChanged = false;
				
				setValue(isNaN(proposedValue) ? 0 : proposedValue, false);
			}
			
			if (enabledChanged)
			{
				enabledChanged = false;
				
				//labelField.enabled = enabled;
				if(super.enabled){
					labelField.addEventListener(MouseEvent.MOUSE_DOWN, labelField_mouseDownHandler);
					labelField.addEventListener(MouseEvent.MOUSE_OVER, labelField_mouseOverHandler);
					labelField.addEventListener(MouseEvent.MOUSE_OUT, labelField_mouseOutHandler);
				} else {
					labelField.removeEventListener(MouseEvent.MOUSE_DOWN, labelField_mouseDownHandler);
					labelField.removeEventListener(MouseEvent.MOUSE_OVER, labelField_mouseOverHandler);
					labelField.removeEventListener(MouseEvent.MOUSE_OUT, labelField_mouseOutHandler);
				}
				inputField.enabled = enabled;
			}
			
			if (tabIndexChanged)
			{
				inputField.tabIndex = _tabIndex;
				
				tabIndexChanged = false;
			}
			
			if (labelChanged)
			{
				labelField.text = _label;
				
				labelChanged = false;
			}
			
			if (particleChanged)
			{
				setValue(_value, true);
				
				labelChanged = false;
			}
		}
		
		/**
		 *  @private
		 *  Return the preferred sizes of the slider.
		 */
		override protected function measure():void
		{
			super.measure();
			
			var widestNumber:Number = minimum.toString().length >
				maximum.toString().length ?
				minimum :
				maximum;
			widestNumber += stepSize;
			
			var lineMetrics:TextLineMetrics = measureText(checkValidValue(widestNumber).toString());
			
			var textHeight:Number = inputField.getExplicitOrMeasuredHeight();
			var labelHeight:Number = labelField.getExplicitOrMeasuredHeight();
			
			var h:Number = Math.max(textHeight, labelHeight);
			h = Math.max(DEFAULT_MEASURED_MIN_HEIGHT, h);
			
			var textWidth:Number = lineMetrics.width + UITextField.TEXT_WIDTH_PADDING;
			var labelWidth:Number = labelField.getExplicitOrMeasuredWidth();
			
			var w:Number = textWidth + labelWidth + 20;
			w = Math.max(DEFAULT_MEASURED_MIN_WIDTH, w);
			
			measuredMinWidth = DEFAULT_MEASURED_MIN_WIDTH;
			measuredMinHeight = DEFAULT_MEASURED_MIN_HEIGHT;
			
			measuredWidth = w;
			measuredHeight = h;
		}
		
		/**
		 *  @private
		 *  Place the buttons to the right of the text field.
		 */
		override protected function updateDisplayList(unscaledWidth:Number,
													  unscaledHeight:Number):void
		{
			super.updateDisplayList(unscaledWidth, unscaledHeight);
			
			var w:Number = labelField.getExplicitOrMeasuredWidth();
			var h:Number = labelField.getExplicitOrMeasuredHeight();
			var h2:Number = labelField.getExplicitOrMeasuredHeight();
			
			labelField.x = 0 - w;
			labelField.y = 2;
			labelField.setActualSize(w, unscaledHeight);
			
			inputField.x = 0;
			inputField.y = 0;
			inputField.setActualSize(unscaledWidth, unscaledHeight);
		}
		
		/**
		 *  @private
		 *  Update the text field. 
		 */
		override public function setFocus():void
		{
			if (stage)
				stage.focus = TextField(inputField.getTextField());
		}
		
		/**
		 *  @private
		 */
		override protected function isOurFocus(target:DisplayObject):Boolean
		{
			return target == inputField || super.isOurFocus(target);
		}
		
		//--------------------------------------------------------------------------
		//
		//  Methods
		//
		//--------------------------------------------------------------------------
		
		/**
		 *  @private
		 *  Verify that the value is within range.
		 */
		private function checkRange(v:Number):Boolean
		{
			return v >= minimum && v <= maximum;
		}
		
		/**
		 *  @private
		 */
		private function checkValidValue(value:Number):Number
		{
			if (isNaN(value))
				return this.value;
			
			var closest:Number = stepSize * Math.round(value / stepSize);
			
			// The following logic has been implemented to fix bug 135045.
			// It assumes that the above line of code which rounds off the
			// value is not removed ! (That is, the precision of the value is
			// never expected to be greater than the step size.
			// ex : value = 1.11111 stepSize = 0.01)
			
			// Use precision of the step to round of the value.
			// When the stepSize is very small the system tends to put it in
			// exponential format.(ex : 1E-7) The following string split logic
			// cannot work with exponential notation. Hence we add 1 to the stepSize
			// to make it get represented in the decimal format.
			// We are only interested in the number of digits towards the right
			// of the decimal place so it doesnot affect anything else.
			var parts:Array = (new String(1 + stepSize)).split(".");
			
			// we need to do the round of (to remove the floating point error)
			// if the stepSize had a fractional value
			if (parts.length == 2)
			{
				var scale:Number = Math.pow(10, parts[1].length);
				closest = Math.round(closest * scale) / scale;
			}
			
			if (closest > maximum)
				return maximum;
			else if (closest < minimum)
				return minimum;
			else
				return closest;
		}
		
		/**
		 *  @private
		 */
		private function setValue(value:Number,
								  sendEvent:Boolean = true,
								  trigger:Event = null):void
		{
			
			var v:Number = checkValidValue(value);
			if (v == lastValue)
				return;
			
			lastValue = _value = v;
			inputField.text = (_particle != "") ? v.toString() + " " + _particle : v.toString();
			
			if (sendEvent)
			{
				var event:NumericSliderEvent =
					new NumericSliderEvent(NumericSliderEvent.CHANGE);
				event.value = _value;
				event.triggerEvent = trigger;
				
				dispatchEvent(event);
			}
			
			dispatchEvent(new FlexEvent(FlexEvent.VALUE_COMMIT));
		}
		
		/**
		 *  @private
		 *  Checks the value in the text field. If it is valid value
		 *  and different from the current value, it is taken as new value.
		 */
		private function takeValueFromTextField(trigger:Event = null):void
		{
			var inputValue:Number = parseInt(inputField.text);
			if ((inputValue != lastValue &&
				(Math.abs(inputValue - lastValue) >= 0.000001 || isNaN(inputValue))) || 
				inputField.text == "")
			{
				var newValue:Number = checkValidValue(parseInt(inputField.text));
				setValue(newValue, trigger != null, trigger);
			}
		}
		
		//--------------------------------------------------------------------------
		//
		//  Overridden event handlers: UIComponent
		//
		//--------------------------------------------------------------------------
		
		/**
		 *  @private
		 *  Remove the focus from the text field.
		 */
		override protected function focusInHandler(event:FocusEvent):void
		{
			super.focusInHandler(event);
			
			var fm:IFocusManager = focusManager;
			if (fm)
				fm.defaultButtonEnabled = false;
		}
		
		/**
		 *  @private
		 *  Remove the focus from the text field.
		 */
		override protected function focusOutHandler(event:FocusEvent):void
		{
			var fm:IFocusManager = focusManager;
			if (fm)
				fm.defaultButtonEnabled = true;
			
			super.focusOutHandler(event);
			
			takeValueFromTextField(event);
		}
		
		//--------------------------------------------------------------------------
		//
		//  Event handlers
		//
		//--------------------------------------------------------------------------
		
		/**
		 *  @private
		 */
		private function inputField_focusInHandler(event:FocusEvent):void
		{
			focusInHandler(event);
			
			// Send out a new FocusEvent because the TextInput eats the event
			// Make sure that it does not bubble.
			dispatchEvent(new FocusEvent(event.type, false, false,
				event.relatedObject,
				event.shiftKey, event.keyCode));
			
			// Wheel event add
			systemManager.addEventListener(MouseEvent.MOUSE_WHEEL, inputField_wheelHandler, true);
		}
		
		/**
		 *  @private
		 */
		private function inputField_focusOutHandler(event:FocusEvent):void
		{
			focusOutHandler(event);
			
			// Send out a new FocusEvent because the TextInput eats the event
			// Make sure that it does not bubble
			dispatchEvent(new FocusEvent(event.type, false, false,
				event.relatedObject,
				event.shiftKey,event.keyCode));
			
			// Wheel event remove
			systemManager.removeEventListener(MouseEvent.MOUSE_WHEEL, inputField_wheelHandler, true);
			systemManager.removeEventListener(MouseEvent.MOUSE_MOVE, labelField_mouseMoveHandler, true);
			systemManager.removeEventListener(MouseEvent.MOUSE_UP, labelField_mouseUpHandler, true);
		}
		
		/**
		 *  @private
		 */
		private function inputField_keyDownHandler(event:KeyboardEvent):void
		{
			var tmpV:Number;
			
			switch (event.keyCode)
			{
				case Keyboard.DOWN:
				{
					tmpV = _value - stepSize;
					setValue(tmpV, true);
					break;
				}
					
				case Keyboard.UP:
				{
					tmpV = stepSize + _value;
					setValue(tmpV, true);
					break;
				}
					
				case Keyboard.HOME:
				{
					inputField.text = minimum.toString();
					setValue(minimum, true);
					break;
				}
					
				case Keyboard.END:
				{
					inputField.text = maximum.toString();
					setValue(maximum, true);
					break;
				}
					
				case Keyboard.ENTER:
				case Keyboard.TAB:
				{
					var inputValue:Number = Number(inputField.text);
					if (inputValue != lastValue &&
						(Math.abs(inputValue - lastValue) >= 0.000001 ||
							isNaN(inputValue)))
					{
						var newValue:Number = checkValidValue(Number(inputField.text));
						inputField.text = newValue.toString();
						setValue(newValue, true);
					}
					
					// Prevent the defaultButton from firing
					event.stopImmediatePropagation();
					break;
				}
			}
			
			// Act as a proxy because the TextInput stops propogation
			dispatchEvent(event);
		}
		
		/**
		 *  @private
		 */
		private function inputField_changeHandler(event:Event):void
		{
			// Stop the event from bubbling up.
			event.stopImmediatePropagation();
			
			var inputValue:Number = parseInt(inputField.text);
			if ((inputValue != value &&
				(Math.abs(inputValue - value) >= 0.000001 || isNaN(inputValue))) || 
				inputField.text == "")
			{
				_value = checkValidValue(inputValue);
			}
		}
		
		/**
		 *  @private
		 */
		private function inputField_wheelHandler(event:MouseEvent):void
		{
			// Prevent the defaultButton from firing
			event.stopImmediatePropagation();
			
			var offset:Number = (event.delta > 0) ? stepSize : stepSize * -1;
			var newValue:Number = _value + offset;
			setValue(newValue, true);
			
			// Act as a proxy because the TextInput stops propogation
			//dispatchEvent(event);
		}
		
		private function inputField_mouseOverHandler (event:MouseEvent):void
		{
			if(CursorManager.currentCursorID != CursorManager.NO_CURSOR)
				event.currentTarget.mouseChildren = false;
		}
		
		private function inputField_mouseOutHandler (event:MouseEvent):void
		{
			event.currentTarget.mouseChildren = true;
		}
		
		/**
		 *  @private
		 */
		
		private function labelField_mouseDownHandler(event:MouseEvent):void
		{
			regX = event.stageX;
			storedValue = _value;
			
			inputField.setFocus();
			inputField.getTextField().setSelection(0, 0);
			
			systemManager.addEventListener(MouseEvent.MOUSE_MOVE, labelField_mouseMoveHandler, true);
			systemManager.addEventListener(MouseEvent.MOUSE_UP, labelField_mouseUpHandler, true);
			//addEventListener(Event.MOUSE_LEAVE, mouseLeaveHandler);
			
			sliderCursorKeep = true;
		}
		
		/**
		 * 	@private
		 * 	Mouse move event handler
		 */
		private function labelField_mouseMoveHandler(event:MouseEvent):void
		{
			event.stopImmediatePropagation();
			
			var newValue:Number = checkValidValue(storedValue + ((event.stageX - regX) * stepSize));
			setValue(newValue, true);
			
			//dispatchEvent(event);
		}
		
		/**
		 * 	@private
		 * 	Mouse up event handler
		 */
		private function labelField_mouseUpHandler(event:MouseEvent):void
		{
			systemManager.removeEventListener(MouseEvent.MOUSE_MOVE, labelField_mouseMoveHandler, true);
			systemManager.removeEventListener(MouseEvent.MOUSE_UP, labelField_mouseUpHandler, true);
			//removeEventListener(Event.MOUSE_LEAVE, stage_mouseLeaveHandler);
			
			regX = NaN;
			
			if(sliderCursorOut)
				CursorManager.removeCursor(sliderCursorId);
			sliderCursorKeep = false;
			
			//dispatchEvent(event);
		}
		
		/**
		 * 	@private
		 * 	Mouse over handler
		 */
		private function labelField_mouseOverHandler(event:MouseEvent):void
		{
			if(!sliderCursorKeep)
				sliderCursorId = CursorManager.setCursor(sliderCursor, CursorManagerPriority.MEDIUM, -7, -2);
			sliderCursorOut = false;
		}
		
		/**
		 * 	@private
		 * 	Mouse over handler
		 */
		private function labelField_mouseOutHandler(event:MouseEvent):void
		{
			if(!sliderCursorKeep)
				CursorManager.removeCursor(sliderCursorId);
			sliderCursorOut = true;
		}
	}
}