import java.io.File

fun main() {
    val file = File("data.txt")

    file.inputStream()
        .bufferedReader()
        .lineSequence()
        .sumOf(::necessaryProgramSize)
        .run(::println)

    file.inputStream()
        .bufferedReader()
        .lineSequence()
        .joinToString("")
        .run(::necessaryProgramSize)
        .run(::println)
}

fun necessaryProgramSize(desiredOutput: String): Int {
    return (1 .. desiredOutput.length)
        .asSequence()
        .first { instructionCount ->
            (0 until instructionCount)
                .all { offset ->
                    (offset until desiredOutput.length step instructionCount)
                        .asSequence()
                        .map { desiredOutput[it] }
                        .filter { it != '?' }
                        .allEqual()
                }
        }
}

fun<T> Sequence<T>.allEqual(): Boolean {
    val first = this.firstOrNull() ?: return true
    return this.all { it == first }
}

main()