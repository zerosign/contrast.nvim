; extends

"await" @keyword.coroutine.contrast_branch
(arrow_function "=>" @punctuation.delimiter.contrast_branch)
["new" "as" "typeof" "keyof" "delete"] @keyword.operator.contrast_quiet
(import_statement "type" @keyword.type.contrast_quiet)

(class_declaration name: (type_identifier) @type.contrast_def)
(interface_declaration name: (type_identifier) @type.contrast_def)
(type_alias_declaration name: (type_identifier) @type.contrast_def)
((method_definition name: (property_identifier) @constructor.contrast_def)
  (#eq? @constructor.contrast_def "constructor"))
