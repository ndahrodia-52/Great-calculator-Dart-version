val numbers: List<Int?> = listOf(1, null, 3, null, 5, 6, null, 8)

// One-liner chain:
val sum = numbers
    .filterNotNull()
    .map { it * 2 }
    .sum()

println("Sum of doubled non-null values: $sum")
