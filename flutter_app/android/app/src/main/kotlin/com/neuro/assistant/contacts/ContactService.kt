package com.neuro.assistant.contacts

import android.content.Context
import android.provider.ContactsContract

class ContactService(private val context: Context) {

    fun searchContacts(query: String): List<Map<String, String>> {
        val results = mutableListOf<Map<String, String>>()
        val uri = ContactsContract.CommonDataKinds.Phone.CONTENT_URI
        val projection = arrayOf(
            ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME,
            ContactsContract.CommonDataKinds.Phone.NUMBER
        )
        val selection = "${ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME} LIKE ?"
        val selectionArgs = arrayOf("%$query%")

        context.contentResolver.query(uri, projection, selection, selectionArgs, null)?.use { cursor ->
            val nameIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.DISPLAY_NAME)
            val numIdx = cursor.getColumnIndex(ContactsContract.CommonDataKinds.Phone.NUMBER)
            while (cursor.moveToNext() && results.size < 10) {
                val name = cursor.getString(nameIdx) ?: ""
                val number = cursor.getString(numIdx) ?: ""
                results.add(mapOf("name" to name, "number" to number))
            }
        }
        return results
    }
}
