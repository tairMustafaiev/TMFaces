import Toybox.Graphics;
import Toybox.Lang;

module FaceKit {

    //! System vector fonts
    (:FaceFonts)
    module FaceFonts {

        //! Load a system font by name
        //! @param face The face name of the font
        //! @param size The height of the font in pixels
        //! @param fallback The result if the watch does not have the font
        function load(face as String, size as Number, fallback as Graphics.FontDefinition) as Graphics.FontType {
            var font = Graphics.getVectorFont({ :face => face, :size => size });
            return font != null ? font : fallback;
        }
    }
}
