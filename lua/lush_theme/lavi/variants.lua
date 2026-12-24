-- Registered variants, in build order. The default "lavi" writes to the
-- unsuffixed output paths; every other variant writes to "-<name>" siblings.
-- Keep in sync with nix/variants.nix.

---@class lavi.Variant
---@field name string Seed file name under palette/variants/
---@field label string Display name, for themes that show one
---@field suffix string Inserted after "lavi" in output file names

---@type lavi.Variant[]
return {
  { name = "lavi", label = "Lavi", suffix = "" },
  { name = "deep", label = "Lavi Deep", suffix = "-deep" },
  { name = "deep-ember", label = "Lavi Deep Ember", suffix = "-deep-ember" },
}
