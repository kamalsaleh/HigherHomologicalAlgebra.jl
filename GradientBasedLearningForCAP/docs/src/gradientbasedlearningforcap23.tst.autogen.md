
```jldoctest
julia> using CAP, MonoidalCategories, CartesianCategories, ToolsForCategoricalTowers, GradientBasedLearningForCAP

julia> # extracted from examples/Expressions.g

julia> sigmoid = Expression( [ "x" ], "Exp(x)/(1+Exp(x))" )
Exp( x ) / (1 + Exp( x ))

julia> sigmoid = AsFunction( sigmoid )
function( vec ) ... end

julia> sigmoid( [ 0 ] )
0.5

julia> points = List( 0.1 * (-20):(20), x -> [ x, sigmoid( [ x ] ) ] )
[ [ -2., 0.119203 ], [ -1.9, 0.130108 ], [ -1.8, 0.141851 ], [ -1.7, 0.154465 ],
  [ -1.6, 0.167982 ], [ -1.5, 0.182426 ], [ -1.4, 0.197816 ], [ -1.3, 0.214165 ],
  [ -1.2, 0.231475 ], [ -1.1, 0.24974 ], [ -1., 0.268941 ], [ -0.9, 0.28905 ],
  [ -0.8, 0.310026 ], [ -0.7, 0.331812 ],  [ -0.6, 0.354344 ], [ -0.5, 0.377541 ],
  [ -0.4, 0.401312 ], [ -0.3, 0.425557 ], [ -0.2, 0.450166 ], [ -0.1, 0.475021 ],
  [ 0., 0.5 ], [ 0.1, 0.524979 ], [ 0.2, 0.549834 ], [ 0.3, 0.574443 ],
  [ 0.4, 0.598688 ], [ 0.5, 0.622459 ], [ 0.6, 0.645656 ], [ 0.7, 0.668188 ],
  [ 0.8, 0.689974 ], [ 0.9, 0.71095 ], [ 1., 0.731059 ], [ 1.1, 0.75026 ],
  [ 1.2, 0.768525 ], [ 1.3, 0.785835 ], [ 1.4, 0.802184 ],  [ 1.5, 0.817574 ],
  [ 1.6, 0.832018 ], [ 1.7, 0.845535 ], [ 1.8, 0.858149 ], [ 1.9, 0.869892 ],
  [ 2., 0.880797 ] ]

julia> labels = List( points, point -> 0 );

julia> ScatterPlotUsingPython( points, labels; size = "100", action = "save" );

```
