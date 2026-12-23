#if Coder
    import Byte

    extension IETF.RFC.`2046`.Multipart.Splitter {
        enum Step {
            case preamble(ArraySlice<Byte>)
            case header(ArraySlice<Byte>)
            case content(ArraySlice<Byte>)
            case partEnd
            case end
            case epilogue(ArraySlice<Byte>)
        }
    }
#endif
