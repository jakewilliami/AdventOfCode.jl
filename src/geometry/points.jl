export Point, RationalPoint
export lattice_point, is_lattice_point
export manhattan_distance, euclidean_distance
export lattice_decomposition, lattice_step
export midpoint, lattice_midpoint
export cross2d, orientation, iscollinear

const Point{N} = CartesianIndex{N} where {N}
const RationalPoint{N} = NTuple{N, Rational{Int}} where {N}

# Convert rational coordinates to a lattice point. Throws InexactError if any coordinate
# is non-integral
lattice_point(p::RationalPoint{N}) where {N} =
    Point(Int.(p))

# A point lies on the integer lattice if all its coordinates are integral
is_lattice_point(p::RationalPoint) = all(isinteger, p)
is_lattice_point(::Point) = true

# Manhattan (L₁) distance between two points.
manhattan_distance(a::CartesianIndex{N}, b::CartesianIndex{N}) where {N} =
    sum(abs, Tuple(a - b))

# Euclidean (L₂) distance between two points.
euclidean_distance(a::CartesianIndex{N}, b::CartesianIndex{N}) where {N} =
    hypot(Tuple(a - b)...)

# Decompose a displacement into a primitive integer step and its multiplier, such that δ = nd
# Returns a named tuple
#
# See also:
#   - math.stackexchange.com/a/301895
#   - math.stackexchange.com/a/5082056
function lattice_decomposition(δ::CartesianIndex{N}) where {N}
    n = gcd(Tuple(δ)...)
    d = iszero(n) ? δ : CartesianIndex(Tuple(δ) .÷ n)

    return (n=n, step=d)
end

lattice_decomposition(a::Point{N}, b::Point{N}) where {N} =
    lattice_decomposition(b - a)

# Find the smallest integer step along the given displacement, preserving its direction.
# This is kind of like finding the gradient.
lattice_step(δ::CartesianIndex) = lattice_decomposition(δ).step

# You can find the smallest step from a towards b preserving gradient, such that the
# displacement between these points is an integer multiple if this step/offeset
lattice_step(a::Point{N}, b::Point{N}) where {N} =
    lattice_step(b - a)

# Compute the exact midpoint between two points.  Returns a RationalPoint{N}.
#
# See implementation:
#   github.com/jakewilliami/advent-of-code/blob/1a624a67/2026/day07/day07.jl#L119
midpoint(a::Point{N}, b::Point{N}) where {N} = Tuple(a + b) .// 2

# Compute the midpoint as a lattice point, requiring integral coordinates.  This will
# throw an InexactError if any coordinate of the midpoint is not integral.
lattice_midpoint(a::Point{N}, b::Point{N}) where {N} =
    lattice_point(midpoint(a, b))

# Compute the scalar cross product of two 2D vectors in (y, x) order
function cross2d(a::CartesianIndex{2}, b::CartesianIndex{2})
    ay, ax = Tuple(a)
    by, bx = Tuple(b)

    return ax*by - ay*bx
end

# Determine the orientation of three ordered points in grid coordinates:
#    1: clockwise
#   -1: anticlockwise
#    0: collinear
#
# Adapted from:
#   - http://www.dcs.gla.ac.uk/~pat/52233/slides/Geometry1x1.pdf
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L222-L239
#   - github.com/jakewilliami/advent-of-code/blob/10835301/2026/day07/day07.jl#L162-L182
orientation(a::Point{2}, b::Point{2}, c::Point{2}) =
    sign(cross2d(b - a, c - a))

# Specialised collinearity check for 2 dimensions
iscollinear(a::Point{2}, b::Point{2}, c::Point{2}) =
    iszero(orientation(a, b, c))

# Three points are collinear if their displacements from a share the same primitive
# directoin, possibly pointing in opposite directions.
function iscollinear(a::Point{N}, b::Point{N}, c::Point{N}) where {N}
    (a == b || a == c) && return true

    d₁, d₂ = lattice_step(a, b), lattice_step(a, c)

    return d₁ == d₂ || d₁ == rot180(d₂)
end
