; extends

[
  (keyword_select) (keyword_from) (keyword_where) (keyword_group) (keyword_order)
  (keyword_having) (keyword_limit) (keyword_join) (keyword_left) (keyword_right) (keyword_inner)
  (keyword_insert) (keyword_into) (keyword_update) (keyword_set) (keyword_delete) (keyword_values)
  (keyword_create) (keyword_alter) (keyword_drop) (keyword_table) (keyword_with) (keyword_union)
] @keyword.contrast_define
(keyword_by) @keyword.operator.contrast_define
(keyword_like) @keyword.contrast_branch
