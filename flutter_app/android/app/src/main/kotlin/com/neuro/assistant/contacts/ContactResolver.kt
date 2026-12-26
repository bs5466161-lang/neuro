package com.neuro.assistant.contacts

import android.content.Context
import android.provider.ContactsContract

data class ContactMatch(
    val name: String,
    val number: String
)

class ContactResolver(private val context: Context) {

    fun resolve(query: String, numberSuffix: String? = null, aliases: Map<String, String> = emptyMap()): List<ContactMatch> {
        val resolvedName = aliases[query.trim().lowercase()] ?: query.trim()
        val matches = mutableListOf<ContactMatch>()
        val uri = ContactsContract.CommonDataKinds.Phone.CONTENT_URI
        val projection = arrayOf(
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
            ContactsContract.CommonDataKinds.Phone.NUMBER
        )

        context.contentResolver.query(uri, projection, null, null, null)?.use { cursor ->
            val nameIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
            val numIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)
            while (cursor.moveToNext()) {
                val name = cursor.getString(nameIdx) ?: continue
                val number = cursor.getString(numIdx) ?: continue
                val cleanNum = number.replace(Regex("[^0-9+]"), "")

                val nameMatches = resolvedName.isEmpty() || name.lowercase().contains(resolvedName.lowercase())
                val suffixMatches = numberSuffix.isNullOrBlank() || cleanNum.endsWith(numberSuffix)

                if (nameMatches && suffixMatches) {
                    matches.add(ContactMatch(name = name, number = cleanNum))
                }
            }
        }
        return matches.distinctBy { it.number }
    }
}
