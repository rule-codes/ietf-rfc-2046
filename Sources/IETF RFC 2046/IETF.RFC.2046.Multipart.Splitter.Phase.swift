#if Coder
    extension IETF.RFC.`2046`.Multipart.Splitter {
        enum Phase {
            case preamble
            case header
            case content
            case epilogue
            case torn
        }
    }
#endif
