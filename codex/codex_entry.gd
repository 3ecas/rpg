class_name CodexEntry
extends RefCounted
## One thing in the encyclopedia.

## Such as "creature:green_slime". Links use this.
var key := ""
var title := ""
var section := Codex.Section.GUIDE
## Entries of the same group stand together under this heading.
var group := ""
## The region it belongs to, or empty.
var region: StringName
var color := Color.WHITE
## The resource or person that the page is about.
var thing: Object
