#if Coder
    import ASCII
    import Byte

    extension IETF.RFC.`2046`.Multipart.Split {
        struct Part {
            let header: ArraySlice<Byte>
            var content: ArraySlice<Byte>
        }
    }
#endif
