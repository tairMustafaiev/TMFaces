import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

(:test)
function faceDrawsWithoutAnError(logger as Test.Logger) as Boolean {
    // The compiler does not find a drawing command that the watch does not have
    var settings = System.getDeviceSettings();
    var bitmap = Graphics.createBufferedBitmap({:width => settings.screenWidth, :height => settings.screenHeight}).get();
    var dc = (bitmap as Graphics.BufferedBitmap).getDc();
    var view = new HorizonView(false, null);
    view.onLayout(dc);
    view.onShow();
    view.onUpdate(dc);
    return true;
}
