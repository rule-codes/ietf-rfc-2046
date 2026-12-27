#if Coder
    extension IETF.RFC.`2046`.Multipart.Splitter {
        enum Delimiter {
            case absent
            case undecided
            case line(next: Int, isClosing: Bool)
        }
    }
#endif
