; extends

"impl" @keyword.contrast_define
"await" @keyword.coroutine.contrast_branch
(try_expression "?" @operator.contrast_exit)

(struct_item name: (type_identifier) @type.contrast_def)
(enum_item name: (type_identifier) @type.contrast_def)
(union_item name: (type_identifier) @type.contrast_def)
(trait_item name: (type_identifier) @type.contrast_def)
(type_item name: (type_identifier) @type.contrast_def)

; Enum variants read as names, not as constants
(enum_variant name: (identifier) @constant.contrast_variant)
((scoped_identifier path: (identifier) @_enum name: (identifier) @constant.contrast_variant)
  (#lua-match? @_enum "^%u")
  (#lua-match? @constant.contrast_variant "^%u%w*%l"))
((scoped_type_identifier path: (identifier) @_enum name: (type_identifier) @constant.contrast_variant)
  (#lua-match? @_enum "^%u"))

; Attributes are metadata
(attribute_item "#" @punctuation.special.contrast_attribute)
(inner_attribute_item ["#" "!"] @punctuation.special.contrast_attribute)
(attribute (identifier) @function.macro.contrast_attribute)
((attribute arguments: (token_tree (identifier) @type.contrast_attribute))
  (#lua-match? @type.contrast_attribute "^%u"))
