import Toybox.Lang;
import Toybox.Test;

(:test)
function designWidthKeepsEachValue(logger as Test.Logger) as Boolean {
    for (var value = 0; value <= Layout.DESIGN_WIDTH; value++) {
        Test.assertEqual(value, Layout.scale(value, Layout.DESIGN_WIDTH));
    }
    return true;
}

(:test)
function valuesFollowTheDisplayWidth(logger as Test.Logger) as Boolean {
    var widths = [390, 416, 454, 466] as Array<Number>;
    var centers = [195, 208, 227, 233] as Array<Number>;
    var rightEdges = [361, 385, 420, 431] as Array<Number>;
    for (var i = 0; i < widths.size(); i++) {
        Test.assertEqual(centers[i], Layout.scale(227, widths[i]));
        Test.assertEqual(rightEdges[i], Layout.scale(420, widths[i]));
        Test.assertEqual(widths[i], Layout.scale(Layout.DESIGN_WIDTH, widths[i]));
    }
    return true;
}
