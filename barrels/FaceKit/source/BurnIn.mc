import Toybox.Lang;

module FaceKit {

    //! Position offset that protects an AMOLED display from burn-in
    (:BurnIn)
    module BurnIn {

        //! The largest offset in pixels, in each direction
        const MAX_OFFSET = 4;

        //! Get the offset for one minute of the day.
        //!
        //! The position goes around the edge of a square, one side each minute, and moves
        //! along the sides every four minutes. Thus, x and y each cover their full range
        //! in any four consecutive minutes. Strokes that are wider than the movement still
        //! keep some pixels lit, so a face must also mask pixels in low-power mode.
        //! @param minute The minute of the day
        //! @return The x and y offset in pixels
        function offset(minute as Number) as [Number, Number] {
            var along = (minute / 4) % (2 * MAX_OFFSET + 1) - MAX_OFFSET;
            switch (minute % 4) {
                case 0:
                    return [-MAX_OFFSET, along];
                case 1:
                    return [-along, -MAX_OFFSET];
                case 2:
                    return [MAX_OFFSET, -along];
                default:
                    return [along, MAX_OFFSET];
            }
        }
    }
}
