/*
Copyright (c) 2007 FlexLib Contributors.  See:
http://code.google.com/p/flexlib/wiki/ProjectContributors

Permission is hereby granted, free of charge, to any person obtaining a copy of
this software and associated documentation files (the "Software"), to deal in
the Software without restriction, including without limitation the rights to
use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
of the Software, and to permit persons to whom the Software is furnished to do
so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
*/

package containers
{
	import flash.events.Event;
	import flash.events.EventPhase;
	import flash.events.MouseEvent;

	import mx.containers.Canvas;
	import mx.managers.CursorManager;
	import mx.managers.CursorManagerPriority;

	/**
	 * <code>DragScrollingCanvas</code> is a Canvas component that allows the user to drag
	 * the contents instead of or in addition to using the scrollbars. There is only one
	 * additional property, childrenDoDrag, which is a Boolean indicating whether or not
	 * a mouse down event on a child component will trigger the dragging.
	 */
	public class DragScrollingCanvas extends Canvas
	{
		[Embed(source="assets/cursors/drag_over.png")]
		[Bindable]
		private var dragOverCursor:Class;

		private var dragOverCursorId:int;

		[Embed(source="assets/cursors/drag_down.png")]
		[Bindable]
		private var dragDownCursor:Class;

		private var dragDownCursorId:int;

		/**
		 *  @private
		 *  Horizontal location where the user pressed the mouse button
		 *  on the canvas to start dragging.
		 */
		private var regX:Number;

		/**
		 *  @private
		 *  Vertical location where the user pressed the mouse button
		 *  on the canvas to start dragging.
		 */
		private var regY:Number;

		/**
		 *  @private
		 *  Horizontal scroll position when the user pressed the mouse
		 *  button on the canvas to start dragging.
		 */
		private var regHScrollPosition:Number;

		/**
		 *  @private
		 *  Vertical scroll position when the user pressed the mouse
		 *  button on the canvas to start dragging.
		 */
		private var regVScrollPosition:Number;

		/**
		 *  @private
		 *  Private boolean to indicate whether mouse events on the child
		 *  components should trigger dragging.
		 */
		private var _childrenDoDrag:Boolean=true;

		/**
		 *  Boolean to indicate whether the mouse events on the child components
		 *  should trigger the dragging. If true, any mouse down events will trigger
		 *  dragging, even if these events happen on a child, like a Button. If set to
		 *  false then only mouse down events directly on the canvas will trigger
		 *  dragging.
		 *
		 *  @default true
		 */
		public function get childrenDoDrag():Boolean
		{
			return this._childrenDoDrag;
		}

		/**
		 *  @private
		 */
		public function set childrenDoDrag(value:Boolean):void
		{
			this._childrenDoDrag=value;
		}

		/**
		 *  @private
		 *  Create child objects.
		 */
		override protected function createChildren():void
		{
			super.createChildren();

			this.addEventListener(MouseEvent.MOUSE_DOWN, startDragging);
			this.addEventListener(MouseEvent.MOUSE_OVER, mouseOverHandler);
			this.addEventListener(MouseEvent.MOUSE_OUT, mouseOutHandler);
		}

		/**
		 * @private
		 * Our dragging handler.
		 */
		protected function startDragging(event:MouseEvent):void
		{
			if (_childrenDoDrag || event.target == this)
			{

				regX=event.stageX;
				regY=event.stageY;

				regHScrollPosition=this.horizontalScrollPosition;
				regVScrollPosition=this.verticalScrollPosition;

				systemManager.addEventListener(MouseEvent.MOUSE_MOVE, systemManager_mouseMoveHandler, true);
				systemManager.addEventListener(MouseEvent.MOUSE_UP, stopDragging, true);
				//systemManager.stage.addEventListener(Event.MOUSE_LEAVE, stage_mouseLeaveHandler);

				dragDownCursorId=CursorManager.setCursor(dragDownCursor, CursorManagerPriority.HIGH, -5, -2);
			}
		}

		/**
		 *  @private
		 *
		 *  This function is taken straight out of the source code for Panel.
		 */
		protected function stopDragging(event:MouseEvent):void
		{
			if (!isNaN(regX))
			{
				regX=NaN;
				regY=NaN;

				systemManager.removeEventListener(MouseEvent.MOUSE_MOVE, systemManager_mouseMoveHandler, true);
				systemManager.removeEventListener(MouseEvent.MOUSE_UP, stopDragging, true);
				//systemManager.stage.removeEventListener(Event.MOUSE_LEAVE, stage_mouseLeaveHandler);

				CursorManager.removeCursor(dragDownCursorId);
			}
		}


		/**
		 *  @private
		 *
		 */
		private function systemManager_mouseMoveHandler(event:MouseEvent):void
		{
			event.stopImmediatePropagation();

			this.verticalScrollPosition=regVScrollPosition - (event.stageY - regY);
			this.horizontalScrollPosition=regHScrollPosition - (event.stageX - regX);
		}

		/**
		 *  @private
		 *
		 *  This function is taken straight out of the source code for Panel.
		 */
		/*
		private function stage_mouseLeaveHandler(event:Event):void
		{
		if (!isNaN(regX))
		stopDragging();

		}
		*/

		protected function mouseOverHandler(event:MouseEvent):void
		{
			dragOverCursorId=CursorManager.setCursor(dragOverCursor, CursorManagerPriority.MEDIUM, -7, -7);
		}

		protected function mouseOutHandler(event:MouseEvent):void
		{
			CursorManager.removeCursor(dragOverCursorId);
		}
	}
}