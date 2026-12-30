import Toybox.Lang;

//! The font styles. A style ID in watchface-config.xml is the ID in get().
module Styles {

    const COUNT = 4;

    // monkey.jungle selects one of the two values for each watch model. The value must agree
    // with the default style in the watchface-config.xml file of that model.
    (:bionic)
    const DEFAULT_ID = 0;

    //! For a watch without a complete Bionic Bold font
    (:noBionic)
    const DEFAULT_ID = 1;

    //! Get a style. Without a selection of the user, the ID is 0, but some watches do not have
    //! that style. Thus, an ID that the watch does not offer gives the default style.
    function get(id as Number) as Style {
        switch (id < DEFAULT_ID || id >= COUNT ? DEFAULT_ID : id) {
            case 0:
                return new Style(["BionicBold"] as Array<String>, [0.502f] as Array<Float>);
            case 2:
                return new Style(["RobotoMedium", "RobotoRegular"] as Array<String>, [0.61f, 0.61f] as Array<Float>);
            case 3:
                return new Style(["PridiRegular", "PridiRegularGarmin"] as Array<String>, [0.426f, 0.491f] as Array<Float>);
            default:
                return new Style(["RobotoCondensedBold"] as Array<String>, [0.61f] as Array<Float>);
        }
    }

    //! Get the thin style of the always-on display
    function lowPower() as Style {
        return new Style(["RobotoCondensedRegular"] as Array<String>, [0.61f] as Array<Float>);
    }
}

//! The system fonts of a style, with the preferred font first. The face uses the first font
//! that the watch has.
class Style {
    var faces as Array<String>;
    //! The part of the line height that a digit fills, for each font
    var digitParts as Array<Float>;

    function initialize(faces as Array<String>, digitParts as Array<Float>) {
        self.faces = faces;
        self.digitParts = digitParts;
    }
}
