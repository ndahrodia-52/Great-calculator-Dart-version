data class User(val name: String, val email: String?)

val users = listOf(
    User("Alex", "alex@example.com"),
    User("Blake", null),
    User("Casey", "casey@work.com")
)

var validEmailCount = 0

users.forEach { user ->
    user.email?.let {
        println(it.uppercase())
        validEmailCount++
    } ?: println("${user.name} has no email")
}

println("Total users with valid emails: $validEmailCount")
