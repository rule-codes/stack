#if Atomic
    public import Stack_Atomic

    extension __StackAtomic {

        public enum Laws {}
    }

    extension __StackAtomic.Laws {

        @inlinable
        public static func link(_ element: Element) -> Bool {
            let word = element.word
            let kept = element.link
            element.link = word
            let held = element.link == word && Element(word: word).link == word
            element.link = 0
            let cleared = Element(word: word).link == 0
            element.link = kept
            return word != 0 && word & 3 == 0 && Element(word: word).word == word && held && cleared
        }
    }
#endif
