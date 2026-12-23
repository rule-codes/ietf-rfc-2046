#if Coder
    extension IETF.RFC.`2046`.Multipart.Writer {

        // UNFROZEN: a list of failures that grows with the checks the writer makes.
        public enum Error: Swift::Error, Hashable {

            case misplaced

            case malformedField(_ name: String)

            case unclosed
        }
    }
#endif
