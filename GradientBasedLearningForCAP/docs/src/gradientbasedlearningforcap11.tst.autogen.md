
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/generate_supported_cap_operations.g

julia> true
true

julia> Para = CategoryOfParametrisedMorphisms( SkeletalSmoothMaps );

julia> CAP_INTERNAL_GENERATE_DOCUMENTATION_FOR_CATEGORY_INSTANCES(
            [
                [ Para, "Category of Parametrised Smooth Maps", 0 ],
            ],
            "GradientBasedLearningForCAP",
            "CategoryOfParametrisedMorphisms.autogen.gd",
            "Category of Parametrised Morphisms",
            "Supported CAP Operations"
        )

julia> Lenses = CategoryOfLenses( SkeletalSmoothMaps );

julia> CAP_INTERNAL_GENERATE_DOCUMENTATION_FOR_CATEGORY_INSTANCES(
            [
                [ Lenses, "Category of Lenses of Smooth Maps", 0 ],
            ],
            "GradientBasedLearningForCAP",
            "CategoryOfLenses.autogen.gd",
            "Category of Lenses",
            "Supported CAP Operations"
        )

```
