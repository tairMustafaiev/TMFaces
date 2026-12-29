import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

(:test)
function themeGivesWarningAtLimits(logger as Test.Logger) as Boolean {
    var levels = [31, 30, 16, 15, 0];
    var sections = [0x12283D, 0x4D2705, 0x4D2705, 0x5A1010, 0x5A1010];
    for (var i = 0; i < levels.size(); i++) {
        var colors = Theme.resolve(Theme.BLUE, levels[i]);
        Test.assertEqualMessage(sections[i], colors.section, "level " + levels[i]);
        Test.assertEqual(i == 0 ? Theme.HEART : Graphics.COLOR_WHITE, colors.heart);
        Test.assertEqual(i == 0 ? Theme.BLUE : Graphics.COLOR_WHITE, colors.sectionIcon);
        // The warning changes only the time section
        Test.assertEqual(Theme.BLUE, colors.accent);
    }
    return true;
}

(:test)
function themeIsDifferentForEachAccent(logger as Test.Logger) as Boolean {
    var accents = [Theme.GRAPHITE, Theme.LIME, Theme.MINT, Theme.BLUE] as Array<Number>;
    var sections = [0x24282B, 0x20280F, 0x12332A, 0x12283D] as Array<Number>;
    for (var i = 0; i < accents.size(); i++) {
        var colors = Theme.resolve(accents[i], 100);
        Test.assertEqual(accents[i], colors.accent);
        Test.assertEqual(accents[i], colors.line);
        Test.assertEqual(sections[i], colors.section);
    }
    Test.assertEqual(0x24282B, Theme.resolve(0x123456, 100).section);
    return true;
}

(:test)
function sunColorFollowsTheDay(logger as Test.Logger) as Boolean {
    Test.assertEqual(Theme.DAY_COLORS[0], Theme.daylight(0.0f));
    Test.assertEqual(Theme.DAY_COLORS[2], Theme.daylight(0.5f));
    Test.assertEqual(Theme.DAY_COLORS[4], Theme.daylight(1.0f));
    // The ends of the arc are outside the range
    Test.assertEqual(Theme.DAY_COLORS[0], Theme.daylight(-0.1f));
    Test.assertEqual(Theme.DAY_COLORS[4], Theme.daylight(1.1f));
    return true;
}

(:test)
function mixUsesEachColorChannel(logger as Test.Logger) as Boolean {
    Test.assertEqual(0x102030, Theme.mix(0x102030, 0xFFEEDD, 0.0f));
    Test.assertEqual(0xFFEEDD, Theme.mix(0x102030, 0xFFEEDD, 1.0f));
    Test.assertEqual(0x204060, Theme.mix(0x000000, 0x4080C0, 0.5f));
    return true;
}
