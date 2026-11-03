# SPDX-License-Identifier: GPL-2.0-or-later
# GradientBasedLearningForCAP: Gradient Based Learning via Category Theory
#
# Implementations
#

InfoPython = NewInfoClass( "InfoPython" );

SetInfoLevel( InfoPython, 0 );

@BindGlobal( "GAP_PYTHON_DIC",
  [ [ "Sin", "Cos", "Tan", "Cot", "Tanh", "Coth", "Log", "Exp", "^", "Sqrt", "AbsoluteValue", "Maximum", "Minimum", "SignFloat", "Relu" ],
    [ "sin", "cos", "tan", "cot", "tanh", "coth", "log", "exp", "**", "sqrt", "Abs", "max", "min", "sign", "relu" ] ] );

for op in [ "Sin", "Cos", "Tan", "Cot", "Tanh", "Coth", "Log", "Exp", "Sqrt","Square", "AbsoluteValue", "SignFloat", "Relu" ]
  
  ## 
  InstallOtherMethod( EvalString( op ),
        [ IsRat ],
    
    EvalString( ReplacedString( "n -> op( Float( n ) )", "op", op ) )
  );
  
end;

##
@InstallGlobalFunction( SelectBasedOnCondition,
  
  function ( bool, x, y )
    
    if (bool)
        return x;
    else
        return y;
    end;
    
end );

##
@InstallGlobalFunction( CallFuncListBasedOnCondition,
  
  function ( bool, f, g, l )
    
    if (bool)
        return CallFuncList( f, l );
    else
        return CallFuncList( g, l );
    end;
    
end );

##
@InstallMethod( Relu,
      [ IsFloat ],
  
  a -> Maximum( a, 0. )
);

##
@InstallMethod( Enumerate,
          [ IsDenseList ],
  
  function ( l )
    
    return ListN( (1):(Length( l )), l, ( i, l_i ) -> [ i, l_i ] );
    
end );

##
@InstallMethod( SplitDenseList,
          [ IsDenseList, IsDenseList ],
  
  function ( l, dims )
    local n, indices;
    
    @Assert( 0, Length( l ) == Sum( dims ) );
    
    n = Length( dims );
    
    indices = List( (0):(n - 1), i -> Sum( dims[ (1):(i) ] ) );
    
    return List( (1):(n), i -> List( (indices[i] + 1):(indices[i] + dims[i]), j -> l[j] ) );
    
end );

##
@InstallMethod( SplitDenseList,
          [ IsDenseList, IsPosInt ],
  
  function ( l, n )
    local a, b, dims;
    
    a = QuoInt( Length( l ), n );
    b = RemInt( Length( l ), n );
    
    dims = @Concatenation( ListWithIdenticalEntries( a, n ), SelectBasedOnCondition( b == 0, [ ], [ b ] ) );
    
    return SplitDenseList( l, dims );
    
end );

##
@InstallGlobalFunction( MultiplyMatrices,
  
  function ( m_1, mat_1, n_1, m_2, mat_2, n_2 )
    
    @Assert( 0, n_1 == m_2 );
    
    if (m_1 == 0 || n_2 == 0)
        return ListWithIdenticalEntries( m_1, [ ] );
    elseif (n_1 == 0)
        return ListWithIdenticalEntries( m_1, ListWithIdenticalEntries( n_2, 0 ) );
    else
        #= comment for Julia
        return mat_1 * mat_2;
        # =#
        return MatrixProduct( mat_1, mat_2 );
    end;
    
end );

##
@InstallGlobalFunction( KroneckerDelta,
  
  function ( a, b )
    
    if (a == b)
        return 1;
    else
        return 0;
    end;
    
end );

##
@InstallMethod( Diff,
        [ IsDenseList, IsString, IsPosInt ],
  
  function ( vars, str, i )
    
    @Assert( 0, i <= Length( vars ) );
    
    return x -> JacobianMatrix( vars, [ str ], [ i ] )( x )[1][1];
    
end );

##
@InstallMethod( Diff,
        [ IsExpression, IsPosInt ],
  
  ( e, i ) -> Diff( Variables( e ), StringGAP( e ), i )
);

##
@InstallMethod( LazyDiff,
        [ IsDenseList, IsString, IsPosInt ],
  
  function ( vars, str, i )
    
    @Assert( 0, i <= Length( vars ) );
    
    return function ( vec )
        local vec_vars, expressions;
        
        if (ForAll( vec, e -> IsFloat( e ) || IsRat( e ) ))
            vec = List( vec, e -> Expression( [ ], StringGAP( e ) ) );
        end;
        
        # obviously
        @Assert( 0, IsDenseList( vec ) && Length( vars ) == Length( vec ) );
        
        # all non-float expressions should have the same variables if any expression is non-float
        expressions = Filtered( vec, e -> IsExpression( e ) );
        @Assert( 0, IsEmpty( expressions ) || ForAll( expressions, e -> Variables( e ) == Variables( expressions[1] ) ) );
        
        if (@not IsEmpty( vec ))
            vec_vars = Variables( vec[1] );
        else
            vec_vars = [ ];
        end;
        
        return Expression( vec_vars, @Concatenation( "Diff( ", StringGAP( vars ), ", \"", StringGAP( str ), "\" , ", StringGAP( i ), ")( ", StringGAP( vec ), " )" ) );
        
      end;
      
end );

##
@InstallMethod( LazyDiff,
        [ IsExpression, IsInt ],
  
  ( e, i ) -> LazyDiff( Variables( e ), StringGAP( e ), i )
);

##
@InstallMethod( SimplifyExpressionUsingPython,
          [ IsDenseList, IsDenseList ],
  
  function ( vars, expressions )
    local constants, indices, exps, dir, input_path, input_file, output_path, import_statement, symbols, functions, g_ops, p_ops, define_exps, simplify, write_output, stream, err, output_file, raw_outputs, outputs, j, i;
    
    if (!( ForAll( expressions, IsString ) && ForAll( vars, IsString ) ))
        TryNextMethod( );
    end;
    
    constants = List( LIST_OF_GLOBAL_CONSTANT_EXPRESSIONS, StringGAP );
    
    vars = @Concatenation( vars, constants );
    
    # create a copy
    expressions = List( (1):(Length( expressions )), i -> expressions[i] );
    
    # skip expressions that contain Diff 
    indices = PositionsProperty( expressions, exp -> PositionSublist( exp, "Diff" ) == fail );
    
    # nothing to simplify (all expressions contain Diff)
    if (IsEmpty( indices ))
        return expressions;
    end;
    
    exps = expressions[ indices ];
    
    dir = DirectoryTemporary( );
    
    input_path = Filename( dir, "expression.py" );
    
    @Info( InfoPython, 1, input_path );
    
    input_file = IO_File( input_path, "w" );
    
    output_path = Filename( dir, "output.txt" );
    
    import_statement = "from sympy import *;\n";
    symbols = @Concatenation( JoinStringsWithSeparator( vars, ", " ), "=symbols( '", JoinStringsWithSeparator( vars, " " ), "' );\n" );
    functions = "max, min, relu=Function('max'), Function('min'), Function('relu'); \n";
    
    g_ops = GAP_PYTHON_DIC[1];
    p_ops = GAP_PYTHON_DIC[2];
    
    for j in (1):(Length( exps ))
      for i in (1):(Length( g_ops ))
         exps[j] = ReplacedString( exps[j], g_ops[i], p_ops[i] );
      end;
    end;
    
    define_exps = @Concatenation( "exps=[", JoinStringsWithSeparator( exps, ", " ), "];\n" );
    
    simplify = "output=[simplify(exp) for exp in exps];\n";
    
    write_output = @Concatenation( "with open('", output_path, "', 'w') as f:\n     for o in output:\n         f.write(str(o)+'\\n')\n" );
    
    IO_Write( input_file, @Concatenation( import_statement, symbols, functions, define_exps, simplify, write_output ) );
    
    IO_Close( input_file );
    
    stream = IO_Popen3( IO_FindExecutable( "python" ), [ input_path ] );
    
    err = @Concatenation( IO_ReadLines( stream.stderr ) );
    
    IO_ReadLines( stream.stdout );
    
    IO_Close( stream.stdin );
    
    IO_Close( stream.stdout );
    
    IO_Close( stream.stderr );
    
    if (@not IsEmpty( err ))
      
      Error( err, "\n" );
      
    end;
    
    output_file = IO_File( output_path, "r" );
    
    raw_outputs = IO_ReadLines( output_file );
    
    IO_Close( output_file );
    
    @Assert( 0, Length( raw_outputs ) == Length( exps ) );
    
    # start with the original expressions; overwrite only those that were simplified
    outputs = ShallowCopy( expressions );
    
    for j in (1):(Length( indices ))
      
      outputs[ indices[j] ] = ReplacedString( raw_outputs[j], "\n", "" );
      
      for i in (1):(Length( g_ops ))
         outputs[ indices[j] ] = ReplacedString( outputs[ indices[j] ], p_ops[i], g_ops[i] );
      end;
      
    end;
    
    return outputs;
    
end );

##
@InstallMethod( SimplifyExpressionUsingPython,
          [ IsDenseList ],
  
  exps -> SimplifyExpressionUsingPython( Variables( exps[1] ), List( exps, StringGAP ) )
);

##
@InstallMethod( JacobianMatrixUsingPython,
          [ IsDenseList, IsDenseList, IsDenseList ],
  
  function ( vars, exps, indices )
    local constants, dir, input_path, input_file, output_path, import_statement, symbols, g_ops, p_ops, define_exps, simplify, write_output, stream, err, output_file, outputs, j, i;
    
    constants = List( LIST_OF_GLOBAL_CONSTANT_EXPRESSIONS, StringGAP );
    
    vars = @Concatenation( vars, constants );
    
    exps = List( (1):(Length( exps )), i -> exps[i] );
    
    dir = DirectoryTemporary( );
    
    input_path = Filename( dir, "expression.py" );
    
    @Info( InfoPython, 1, input_path );
    
    input_file = IO_File( input_path, "w" );
    
    output_path = Filename( dir, "output.txt" );
    
    import_statement = "from sympy import *;\n";
    symbols = @Concatenation( JoinStringsWithSeparator( vars, ", " ), "=symbols( '", JoinStringsWithSeparator( vars, " " ), "' );\n" );
    
    g_ops = GAP_PYTHON_DIC[1];
    p_ops = GAP_PYTHON_DIC[2];
    
    for j in (1):(Length( exps ))
      for i in (1):(Length( g_ops ))
         exps[j] = ReplacedString( exps[j], g_ops[i], p_ops[i] );
      end;
    end;
    
    define_exps = @Concatenation( "exps=Matrix([", JoinStringsWithSeparator( exps, ", " ), "]);\n" );
    
    simplify = @Concatenation( "output=exps.jacobian([", JoinStringsWithSeparator( vars[indices], "," ), "]);\n" );
    
    write_output = @Concatenation( "with open('", output_path, "', 'w') as f:\n     for o in output:\n         f.write(str(o)+'\\n')\n" );
    
    IO_Write( input_file, @Concatenation( import_statement, symbols, define_exps, simplify, write_output ) );
    
    IO_Close( input_file );
    
    stream = IO_Popen3( IO_FindExecutable( "python" ), [ input_path ] );
    
    err = @Concatenation( IO_ReadLines( stream.stderr ) );
    
    IO_ReadLines( stream.stdout );
    
    IO_Close( stream.stdin );
    
    IO_Close( stream.stdout );
    
    IO_Close( stream.stderr );
    
    if (@not IsEmpty( err ))
      
      Error( err, "\n" );
      
    end;
    
    output_file = IO_File( output_path, "r" );
    
    outputs = IO_ReadLines( output_file );
    
    IO_Close( output_file );
    
    @Assert( 0, Length( outputs ) == Length( indices ) * Length( exps ) );
    
    for j in (1):(Length( outputs ))
      
      outputs[j] = ReplacedString( outputs[j], "\n", "" );
      
      for i in (1):(Length( g_ops ))
         outputs[j] = ReplacedString( outputs[j], p_ops[i], g_ops[i] );
      end;
      
    end;
    
    outputs = List( (0):(Length( exps ) - 1), i -> outputs[(i * Length( indices ) + 1):(( i + 1 ) * Length( indices ))] );
    
    return outputs;
    
end );

##
@InstallMethod( JacobianMatrixUsingPython,
          [ IsDenseList, IsDenseList ],
  
  ( exps, indices ) -> JacobianMatrixUsingPython( Variables( exps[1] ), List( exps, StringGAP ), indices )
);

##
@InstallMethod( JacobianMatrix,
          [ IsDenseList, IsDenseList, IsDenseList ],
  
  function ( vars, exps, indices )
    local jacobian_matrix;
    
    jacobian_matrix = JacobianMatrixUsingPython( vars, exps, indices );
    
    jacobian_matrix =
      @Concatenation( "[", JoinStringsWithSeparator( List( jacobian_matrix, row -> @Concatenation( "[", JoinStringsWithSeparator( row, ", " ), "]" ) ), ", " ), "]" );
    
    return AsFunction( vars, jacobian_matrix );
    
end );

##
@InstallMethod( JacobianMatrix,
        [ IsDenseList, IsDenseList ],
  
  function ( exps, indices )
    
    if (@not ForAll( exps, IsExpression ))
        TryNextMethod( );
    end;
    
    return JacobianMatrix( Variables( exps[1] ), List( exps, StringGAP ), indices );
    
end );

##
@InstallMethod( JacobianMatrix,
          [ IsDenseList, IsFunction, IsDenseList ],
  
  function ( vars, map_func, indices )
    
    return JacobianMatrix( map_func( CreateContextualVariables( vars ) ), indices );
    
end );


##
@InstallMethod( LazyJacobianMatrix,
          [ IsDenseList, IsDenseList, IsDenseList ],
  
  function ( vars, exps, indices )
    
    return vec -> List( exps, exp -> List( indices, index -> LazyDiff( vars, exp, index )( vec ) ) );
    
end );

##
@InstallMethod( LazyJacobianMatrix,
          [ IsDenseList, IsDenseList ],
  
  ( exps, indices ) -> LazyJacobianMatrix( Variables( exps[1] ), List( exps, StringGAP ), indices )
);

##
@InstallMethod( LazyJacobianMatrix,
          [ IsDenseList, IsFunction, IsDenseList ],
  
  function ( vars, map_func, indices )
    local exps;
    
    # dirty hack to prevent evaluating the function each time on a dummy input!
    exps = fail;
    
    return function( vec )
         
        if (exps == fail)
          exps = map_func( CreateContextualVariables( vars ) );
        end;
        
        return LazyJacobianMatrix( exps, indices )( vec );
        
      end;
      
end );

@InstallMethod( LaTeXOutputUsingPython,
          [ IsDenseList, IsDenseList ],
  
  function ( vars, exps )
    local constants, evaluate, dir, input_path, input_file, output_path, import_statement, symbols, functions, g_ops, p_ops, define_exps, simplify, write_output, stream, err, output_file, outputs, j, i, exp, o;
    
    exps = List( (1):(Length( exps )), i -> exps[i] );
    
    constants = List( LIST_OF_GLOBAL_CONSTANT_EXPRESSIONS, StringGAP );
    
    evaluate = CAP_INTERNAL_RETURN_OPTION_OR_DEFAULT( "evaluate", true );
    
    evaluate = SelectBasedOnCondition( evaluate, "True", "False" );
    
    vars = @Concatenation( vars, constants );
    
    dir = DirectoryTemporary( );
    
    input_path = Filename( dir, "expression.py" );
    
    @Info( InfoPython, 1, input_path );
    
    input_file = IO_File( input_path, "w" );
    
    output_path = Filename( dir, "output.txt" );
    
    import_statement = "from sympy import *;\n";
    symbols = @Concatenation( JoinStringsWithSeparator( vars, ", " ), "=symbols( '", JoinStringsWithSeparator( vars, " " ), "' );\n" );
    functions = "max, min, Relu=Function('max'), Function('min'), Function('Relu'); \n";
    
    g_ops = GAP_PYTHON_DIC[1];
    p_ops = GAP_PYTHON_DIC[2];
    
    for j in (1):(Length( exps ))
      
      for i in (1):(Length( g_ops ))
         exps[j] = ReplacedString( exps[j], g_ops[i], p_ops[i] );
      end;
      
      exps[j] = @Concatenation( "parse_expr(\"", exps[j], "\", evaluate=", evaluate, ")" );
      
    end;
    
    define_exps = @Concatenation( "exps=[", JoinStringsWithSeparator( exps, ", " ), "];\n" );
    
    simplify = "output=[printing.latex(exp) for exp in exps];\n";
    
    write_output = @Concatenation( "with open('", output_path, "', 'w') as f:\n     for o in output:\n         f.write(str(o)+'\\n')\n" );
    
    IO_Write( input_file, @Concatenation( import_statement, symbols, functions, define_exps, simplify, write_output ) );
    
    IO_Close( input_file );
    
    stream = IO_Popen3( IO_FindExecutable( "python" ), [ input_path ] );
    
    err = @Concatenation( IO_ReadLines( stream.stderr ) );
    
    IO_ReadLines( stream.stdout );
    
    IO_Close( stream.stdin );
    
    IO_Close( stream.stdout );
    
    IO_Close( stream.stderr );
    
    if (@not IsEmpty( err ))
      
      Error( err, "\n" );
      
    end;
    
    output_file = IO_File( output_path, "r" );
    
    outputs = IO_ReadLines( output_file );
    
    IO_Close( output_file );
    
    @Assert( 0, Length( outputs ) == Length( exps ) );
    
    for j in (1):(Length( outputs ))
      
      outputs[j] = ReplacedString( outputs[j], "\n", "" );
      
    end;
    
    return outputs;
    
end );

##
@InstallMethod( LaTeXOutputUsingPython,
          [ IsDenseList ],
  
  exps -> LaTeXOutputUsingPython( Variables( exps[1] ), List( exps, StringGAP ) )
);

##
@InstallMethod( LaTeXOutputUsingPython,
          [ IsExpression ],
  
  e -> LaTeXOutputUsingPython( [ e ] )[1]
);


## if the gap function is very large then compiling it using cython takes forever ...
##
@InstallMethod( AsCythonFunction,
          [ IsDenseList, IsDenseList, IsDenseList ],
  
  function ( vars, function_names, functions )
    local nr_functions, g_ops, p_ops, dir, cython_functions, import_statement, setup_py_path, setup_py, build_py_path, build_py, stream, err, j, i;
    
    nr_functions = Length( functions );
    
    @Assert( 0, Length( vars ) == nr_functions && Length( function_names ) == nr_functions );
    
    g_ops = GAP_PYTHON_DIC[1];
    p_ops = GAP_PYTHON_DIC[2];
    
    for j in (1):(nr_functions)
       
      for i in (1):(Length( g_ops ))
          functions[j] = ReplacedString( functions[j], g_ops[i], p_ops[i] );
      end;
      
    end;
    
    dir = DirectoryTemporary( );
    
    @Info( InfoPython, 1, dir );
    
    cython_functions = Filename( dir, "cython_functions.pyx" );
    
    cython_functions = IO_File( cython_functions, "w" );
    
    import_statement = @Concatenation(
                "cimport cython;\n",
                "from sympy import *;\n\n",
                "@cython.boundscheck(False)\n",
                "@cython.wraparound(False)\n\n" );
    
    IO_Write( cython_functions, import_statement );
    
    IO_Write( cython_functions,
          @Concatenation(
                  "def relu(double x):\n     ",
                  "return max( x, 0 )",
                  "\n\n" ) );
    
    for i in (1):(nr_functions)
      
      IO_Write( cython_functions,
          @Concatenation(
                  "def ",
                  @Concatenation( function_names[i], "_" ),
                  "(",
                  JoinStringsWithSeparator( List( vars[i], var -> @Concatenation( "double ", var ) ), ", " ),
                  "):\n     ",
                  "return ",
                  functions[i],
                  "\n\n" ) );
      
      IO_Write( cython_functions,
          @Concatenation(
                  "def ",
                  function_names[i],
                  "(vec):\n     ",
                  "return ",
                  function_names[i],
                  "_(*vec)",
                  "\n\n" ) );
      
    end;
    
    IO_Close( cython_functions );
    
    setup_py_path = Filename( dir, "setup.py" );
    
    setup_py = IO_File( setup_py_path, "w" );
    
    IO_Write( setup_py,
      @Concatenation(
            "from setuptools import setup;\n",
            "from Cython.Build import cythonize;\n\n",
            "setup( ext_modules == cythonize(\"cython_functions.pyx\", compiler_directives=['language_level': '3'] ) )" ) );
    
    IO_Close( setup_py );
    
    build_py_path = Filename( dir, "build.py" );
    
    build_py = IO_File( build_py_path, "w" );
    
    IO_Write( build_py,
      @Concatenation(
        "import subprocess\n",
        "import os\n\n",
        "working_dir == \"",
        Filename( dir, "" ),
        "\"\n\n",
        "subprocess.run([\"python\", \"setup.py\", \"build_ext\", \"--inplace\"], cwd=working_dir)" ) );
    
    IO_Close( build_py );
    
    stream = IO_Popen3( IO_FindExecutable( "python" ), [ build_py_path ] );
    
    err = @Concatenation( IO_ReadLines( stream.stderr ) );
    
    IO_ReadLines( stream.stdout );
    
    IO_Close( stream.stdin );
    
    IO_Close( stream.stdout );
    
    IO_Close( stream.stderr );
    
    if (@not IsEmpty( err ))
      
      Error( err, "\n" );
      
    end;
    
    return @Concatenation( "cd ", Filename( dir, "" ), "\n\n",
      "start python!\n\n",
      "from cython_functions import ",
      JoinStringsWithSeparator( function_names, ", " ),
      ";\n\n# ",
      "w == [ ", StringGAP( Length( vars[1] ) ), " entries :) ]\n\n# ",
      function_names[1],
      "(w)" );
    
end );

##
@InstallMethod( ScatterPlotUsingPython,
      [ IsDenseList, IsDenseList ],
  
  function ( points, labels )
  local dir, path, file, size, action, stream, err, p;
  
  dir = DirectoryTemporary( );
  
  @Info( InfoPython, 1, dir );
  
  path = Filename( dir, "plot.py" );
  
  file = IO_File( path, "w" );
  
  size = CAP_INTERNAL_RETURN_OPTION_OR_DEFAULT( "size", "100" );
  
  action = CAP_INTERNAL_RETURN_OPTION_OR_DEFAULT( "action", "show" );
  
  IO_Write( file,
    @Concatenation(
    "import matplotlib.pyplot as plt\n",
    "import matplotlib.patches as patches\n\n",
    
    "points =", StringGAP( points ), "\n",
    "labels == [ str(label) for label in ", StringGAP( labels ), "]\n",
    
    "# Convert the points to separate x and y lists\n",
    "x1 == [p[0] for p in points]\n",
    "y1 == [p[1] for p in points]\n",
    
    "# Unique classes (use sorted order to make mapping deterministic)\n",
    "unique_classes == sorted(set(labels))\n",
    
    "# NumberGAP of unique classes\n",
    "num_classes == len(unique_classes)\n",
    
    "marker_list == ['+', '*', 'o', 'v', '^', '<', '>', '1', '2', '3', '4', 's', 'p', 'x', 'h', 'H', '.', ',', 'D', 'd', '|', '_']\n",
    
    "# Generate a deterministic list of colors from a fixed colormap\n",
    "colormap == plt.get_cmap('viridis')\n",
    "colors == [colormap(i / max(num_classes - 1, 1)) for i in range(num_classes)]\n",
    
    "# Map classes to styles deterministically (by sorted class order)\n",
    "style_map == [cls: colors[i] for i, cls in enumerate(unique_classes)]\n",
    "markers == [cls: marker_list[i % len(marker_list)] for i, cls in enumerate(unique_classes)]\n",
    
    "# Create a figure and an axes\n",
    "fig, ax == plt.subplots()\n",
    
    "# Create a scatter plots\n",
    "for cls in unique_classes:",
    "\n     ",
    "x1_class == [x1[i] for i in range(len(x1)) if labels[i] == cls]",
    "\n     ",
    "y1_class == [y1[i] for i in range(len(y1)) if labels[i] == cls]",
    "\n     ",
    "scatter1 == plt.scatter(x1_class, y1_class, color=style_map[cls], marker=markers[cls], s=", size, ", label=cls)\n",
    
    "# SetGAP the limits of the plot based on min and max values of x and y\n",
    "plt.xlim(min(x1) - 0.1, max(x1) + 0.1)\n",
    "plt.ylim(min(y1) - 0.1, max(y1) + 0.1)\n",
    
    "plt.xlabel('X-axis')\n",
    "plt.ylabel('Y-axis')\n",
    "plt.title('Scatter Plot using Matplotlib')\n",
    "plt.legend()\n",
    SelectBasedOnCondition(
      action == "save",
      @Concatenation( "plt.savefig('", Filename( dir, "plot.png" ), "', dpi=400)\n" ),
      "plt.show()\n" ) ) );
  
  IO_Close( file );
  
  stream = IO_Popen3( IO_FindExecutable( "python" ), [ path, "&" ] );
  
  err = @Concatenation( IO_ReadLines( stream.stderr ) );
  
  IO_ReadLines( stream.stdout );
  
  IO_Close( stream.stdin );
  
  IO_Close( stream.stdout );
  
  IO_Close( stream.stderr );
  
  if (@not IsEmpty( err ))
    
    Error( err, "\n" );
    
  end;
  
  return dir;
  
end );
