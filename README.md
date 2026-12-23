# AdventOfCode.jl

[![Build Status](https://github.com/jakewilliami/AdventOfCode.jl/actions/workflows/CI.yml/badge.svg?branch=master)](https://github.com/jakewilliami/AdventOfCode.jl/actions/workflows/CI.yml?query=branch%3Amaster)

Common helper functions used in various Advent of Code solutions.

To add this to a day's solution, create a project and add the module [as described here](https://stackoverflow.com/a/65985105).

## Library Documentation

Modules I have written that are nested within the `AdventOfCode` module to help with various common logic:
  - Types: useful general types.
  - Parsing: helpful parser methods for AoC input.
  - Multidimensional: provides various multidimensional helper functions for working with indices and offsets.
  - Ranges: useful methods for handling ranges.
  - Geometry: useful methods on geometric objects such as lines and shapes.

### Types

  - `UnorderedPair`: a pair of elements whose order does not matter.  Effectively a `Set` of size 2.

### Parsing

  - `get_integers(s::String; negatives::Bool = false) -> Vector{Int}`: extract all integers from a string.
  - `readlines_into_char_matrix(file::String) -> Matrix{Char}`: read file as character matrix.
  - `readlines_into_int_matrix(file::String) -> Matrix{Int}`: read file as integer matrix.

### Multidimensional

#### Cartesian

  - `origin(n::Integer) -> CartesianIndex{N}`: the origin in ℝⁿ (can also use `𝟘`; `\bbzero<tab>`).
  - `abs(i::CartesianIndex{N}) -> CartesianIndex{N}`: take the absolute value of each component of the Cartesian index and return a new `CartesianIndex` with only positive components.

#### Indexing

  - `hasindex(M::AbstractArray{T}, i::CartesianIndex{N}) -> bool`: does the array have the specified index?
  - `tryindex(M::AbstractArray{T}, i::CartesianIndex{N}) -> Union{T, Nothing}`: gets the element of the array at a specified index, or nothing if it doesn't have that index.

#### Indices

  - `CartesianIndicesRowWise(::AbstractArray)`: iterate row-wise over the cartesian indices of the array.
  - `boundary_indices(A::AbstractArray, d::Direction{N})`: return the `CartesianIndices` along the boundary of the array `A` in cardinal direction `d`.

#### Directions

  - `Direction{N}`: convenient type alias for `CartesianIndex{N}`.
  - `direction(i::CartesianIndex{N}) -> CartesianIndex{N}`: get the Cartesian direction offset of the specified index; e.g., `(-3, 3)` has the `(-1, 1)` direction.
  - `is_direction(i::CartesianIndex{N}) -> bool`: test whether a vector is a unit direction (e.g., `(-1, 1)` is a direction but `(-3, 3)` is not).
  - `opposite_direction(i::CartesianIndex{N}) -> CartesianIndex{N}`: get the direction vector that directly opposes the given one.
  - `rotl90`, `rotr90`, and `rot180`: additional (`Base`-extended) functions to rotate direction vectors by various angles.
  - `cardinal_directions(dim::I; include_origin::Bool = false) -> Vector{CartesianIndex}`: Find all direction offsets in the specified dimension (can also use `orthogonal_directions`).
  - `cartesian_directions(dim::I; include_origin::Bool = false) -> Vector{CartesianIndex}`: Find all direction offsets (including diagonal) in the specified dimension.
  - Direction constants:
    - `INDEX_LEFT`, `INDEX_RIGHT`, `INDEX_ABOVE`, `INDEX_BELOW`
    - `INDEX_WEST`, `INDEX_EAST`, `INDEX_NORTH`, `INDEX_SOUTH`
    - `INDEX_UP`, `INDEX_DOWN`
    - `INDEX_TOP_LEFT`, `INDEX_TOP_RIGHT`, `INDEX_BOTTOM_LEFT`, `INDEX_BOTTOM_RIGHT`
    - `INDEX_NORTH_WEST`, `INDEX_NORTH_EAST`, `INDEX_SOUTH_WEST`, `INDEX_SOUTH_EAST`

#### Adjacencies

  - `n_faces(n::Integer) -> Integer`: the number of faces of a point/square/[hyper]cube in ℝⁿ.
  - Number of adjacencies:
    - `n_cardinal_adjacencies(n::Integer) -> Integer`: the number of points cardinally adjacent to any given point in ℝⁿ.
    - `n_adjacencies(n::Integer) -> Integer`: the number of points adjacent to any given point in ℝⁿ (including diagonally).
  - `areadjacent(i::CartesianIndex{N}, j::CartesianIndex{N}) -> bool`: are two indices `i` and `j` adjacent?
  - Adjacent elements:
    - `cardinal_adjacencies(M::AbstractArray{T}, i::CartesianIndex{N}) -> Vector{T}`: the cardinally adjacent elements to the specified index within the array (can also use `orthogonal_adjacencies`).
    - `cartesian_adjacencies(M::AbstractArray{T}, i::CartesianIndex{N}) -> Vector{T}`: the adjacent elements (including diaginally) to the specified index within the array.
  - Adjacent indices:
    - `adjacent_cardinal_indicies(M::AbstractArray{T}, i::CartesianIndex{N}) -> Vector{T}`: the cardinally adjacent indices to the specified index within the array (can also use `adjacent_orthogonal_indices`).
    - `adjacent_cartesian_indices(M::AbstractArray{T}, i::CartesianIndex{N}) -> Vector{T}`: the adjacent indices (including diaginally) to the specified index within the array.
  - Adjacent elements with indices:
    - `cardinal_adjacencies_with_indices(M::AbstractArray{T}, i::CartesianIndex{N}) -> Vector{Tuple{CartesianIndex{N}, T}}`: the cardinally adjacent elements and indices to the specified index within the array (can also use `orthogonal_adjacencies_with_indices`).
    - `cartesian_adjacencies_with_indices(M::AbstractArray{T}, i::CartesianIndex{N}) -> Vector{Tuple{CartesianIndices{N}, T}}`: the adjacent elements and indices (including diaginally) to the specified index within the array.

### Ranges

  - `RangeSet{T}`: data type which represents a sorted, nonempty, mutually disjoint, and nonadjacent set of ranges, upon which operations can be made.  We define `union`, `intersect`, and `setdiff` operations on this type.  Additionally, we define mutation operations `push!`, `union!`, and `empty!`.
  - `consolidate_ranges!(::Vector{UnitRange}; adjacent::Bool=true) -> ::Vector{UnitRange}`: reduce/compress overlapping or adjacent ranges (we also offer a non-modifying version).
  - `subtract_range(a::UnitRange, b::UnitRange) -> RangeSet`: return the set of ranges covered by `a` minus those in `b`.  See also `setdiff(::RangeSet, UnitRange)`.

### Geometry

  - `Point{N}`: convenient type alias for `CartesianIndex{N}`.
  - `RationalPoint{N}`: convenient type alias for `NTuple{N, Rational{Int}}` (which we have to use ).
  - `lattice_point`: convert `RationalPoint{N}` to `Point{N}` if the point lies on the lattice.
  - `is_lattice_point`: check whether the `RationalPoint{N}` lies on the lattice.
  - `Line{N}` and `LineSegment{N}`: types representing an infinite line or a segment on one, with constructors `{Line, LineSegment}(a::Point{N}, b::Point{N})`.  Both types support membership checks (i.e., is _p_ ∈ _L_, or does point _p_ exist on the line _L_).
  - `eachpoint(L::LineSegment)` (lazy) and `points_on_line(L::LineSegment)` (eager): get points on a line segment.  Both functions also support arguments to get points on an infinite line `L::Line` within bounds `bounds::CartesianIndices`.  For convenience, instead of `bounds`, you can pass an array to it and it will compute the points on a line that fall within the indices of that array.
  - `rasterise_line(L::LineSegment{2})`: rasterise a line segment using [Bresenham's line algorithm](https://en.wikipedia.org/wiki/Bresenham's_line_algorithm).  Use this function when approximating a continuous line on a discrete grid, rather than finding all the lattice points that lie exactly on it (which is handled by `eachpoint`/`points_on_line`).
  - `intersects(L₁, L₂)`: determine whether two `Line`s or `LineSegment`s intersect, or `nothing` if none exist.
  - `intersection_point(L₁, L₂)`: determine the _unique_ intersection point (a `RationalPoint{N}`) of two `Line`s or `LineSegment`s, or `nothing` if none exist.
  - `points_of_intersection(L₁, L₂)`: determine all intersecting points (`RationalPoint{N}`s) of two `Line`s or `LineSegment`s.
  - `{manhattan, euclidean}_distance(a::Point{N}, b::Point{N})`: distances between coordinates/points in ℝᴺ.  Manhattan distance is always integral, whereas Euclidean distance (the distance "as the crow flies"; i.e., the hypotenuse) is a float.
  - `lattice_step(δ::CartesianIndex{N})` and `lattice_step(a::Point{N}, b::Point{N})`: compute the smallest step given a direction vector that preserves the slope of the line.  This is kind of like the gradient.  Given two points, it computes the smallest step from `a` towards `b` that preserves the gradient.
  - `lattice_decomposition(δ::CartesianIndex{N})` and `lattice_decomposition(a::Point{N}, b::Point{N})`: same as above, but instead of returning just the gradient _d_, also returns the multiple _n_ such that δ = _nd_.  A bit like prime factorisation.
  - `midpoint(a::Point{N}, b::Point{N})` and `lattice_midpoint(a::Point{N}, b::Point{N})`: get the exact midpoint between `a` and `b` as an `RationalPoint{N}`, or the lattice midpoint (if an integral solution exists) as a `Point{N}`.
  - `orientation(a::Point{2}, b::Point{2}, c::Point{2})` and `iscollinear(a::Point{N}, b::Point{N}, c::Point{N})`: orientation and collinearity checks for three points in space.  `orientation` only currently implemented for ℝ², because in higher dimensions, clockwise or anticlockwise orientation repends on which side of the plane you're viewing them from.

## Other

### Commonly Used Packages

These are modules I have not written (packages) that I tend to find very useful in AoC solutions:
  - Standard library:
    - Statistics: for `mean` and `median` functions.
	- LinearAlgebra: for any sufficiently advanced matrix operations that aren't in `Base`.
  - External:
	- Combinatorics: for finding combinations and permutations of relatively small sets (useful in brute force solutions).
	- CircularList: a library written by Tom Kwong that implements a _circular_ doubly-linked list.
    - DataStructures: for structures such as `Queue` or `Stack`, and `DefaultDict`.
	- Graphs: when BFS is not sufficient and I don't want to implement Dijkstra's.
	- LP (Linear Programming): optimisation libraries including:
	  - JuMP: modeling language for mathematical optimisation.
	  - HiGHS: optimiser for linear solving.
	  - GLPK: another optimiser.
    - MultidimensionalTools: a library written by _moi_, useful for various multidimensional problems.
	- StatsBase: namely for its `countmap` function.
