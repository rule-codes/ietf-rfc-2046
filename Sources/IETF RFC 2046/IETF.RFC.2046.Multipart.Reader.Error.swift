#if Coder
    extension IETF.RFC.`2046`.Multipart.Reader {

        // UNFROZEN: a list of failures that grows with the checks the reader makes.
        public enum Error: Swift::Error, Hashable {

            case unclosed

            case malformedField(_ line: String)

            case headerLimit

            case partLimit
        }
    }
#endif
