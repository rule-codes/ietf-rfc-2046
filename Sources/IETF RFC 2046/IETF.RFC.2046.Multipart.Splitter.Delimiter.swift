#if Coder
    extension IETF.RFC.`2046`.Multipart.Splitter {
        enum Delimiter {
            case absent
            case undecided
            case interior(next: Int)
            case closing(next: Int)
        }
    }
#endif
