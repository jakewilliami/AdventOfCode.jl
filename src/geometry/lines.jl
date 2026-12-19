export Line, LineSegment
export eachpoint, points_on_line
export intersects


### Type Definitions ###

# An infinite line defined by a point and a primitive integer displacement:
#
#   L = {a + td : t ∈ ℝ}
struct Line{N}
    a::Point{N}
    step::CartesianIndex{N}

    function Line(a::Point{N}, b::Point{N}) where {N}
        a == b && throw(ArgumentError("A line requires two distinct points"))

        return new{N}(a, lattice_step(a, b))
    end
end

# A finite line segment bounded by its two endpoints
struct LineSegment{N}
    a::Point{N}
    b::Point{N}
end

# Get the line from a line segment
Line(L::LineSegment) = Line(L.a, L.b)


### Elementhood ###

# A point belongs to an infinite line if it is collinear with any two distinct points on
# that line
Base.in(p::Point{N}, L::Line{N}) where {N} =
    iscollinear(L.a, L.a + L.step, p)


### Point Iteration ###

# A point belongs to a line segment if it is collinear with its endpoints *and* it lies
# within the line's bounds
#
# Adapted from:
#   - http://www.dcs.gla.ac.uk/~pat/52233/slides/Geometry1x1.pdf
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L215-L220
function Base.in(p::Point{N}, L::LineSegment{N}) where {N}
    iscollinear(L.a, L.b, p) || return false

    return all(
        min(L.a[k], L.b[k]) <= p[k] <= max(L.a[k], L.b[k])
        for k in 1:N
    )
end

# Iterate over points at the specified integer steps from a
_eachpoint(a::Point{N}, step::CartesianIndex{N}, Ks::UnitRange{Int}) where {N} =
    (a + k*step for k in Ks)

# Enumerate all lattice points on a line segment, including its endpoints
function eachpoint(L::LineSegment)
    ld = lattice_decomposition(L.a, L.b)

    return _eachpoint(L.a, ld.step, 0:ld.n)
end

# Determine the range of integer steps along L that fall within bounds
function _line_step_range(L::Line{N}, bounds::CartesianIndices{N}) where {N}
    isempty(bounds) && return 1:0

    lo, hi = first(bounds), last(bounds)
    k_lo, k_hi = typemin(Int), typemax(Int)

    for i in 1:N
        a, d = L.a[i], L.step[i]

        if iszero(d)
            # This coordinate remains constant along the entire line
            lo[i] <= a <= hi[i] || return 1:0
            continue
        end

        # A negative displacement reverses the bounds on k
        x, y = d > 0 ? (lo[i], hi[i]) : (hi[i], lo[i])

        k_lo = max(k_lo, cld(x - a, d))
        k_hi = min(k_hi, fld(y - a, d))

        k_lo <= k_hi || return 1:0
    end

    return k_lo:k_hi
end

# Enumerate all lattice points on an infinite line within the bounding box defined by
# `bounds`.
#
# See implementation:
#   - github.com/jakewilliami/advent-of-code/blob/ed617db6/2024/day08/day08.jl#L36-L70
eachpoint(L::Line{N}, bounds::CartesianIndices{N}) where {N} =
    _eachpoint(L.a, L.step, _line_step_range(L, bounds))

# Points on a line that falls within the indices of an array A
eachpoint(L::Line{N}, A::AbstractArray{T, N}) where {T, N} =
    eachpoint(L, CartesianIndices(A))

# Eagerly collect the lattice points into a vector
points_on_line(L::LineSegment) = collect(eachpoint(L))
points_on_line(L::Line{N}, bounds::CartesianIndices{N}) where {N} =
    collect(eachpoint(L, bounds))
points_on_line(L::Line{N}, A::AbstractArray{T, N}) where {T, N} =
    collect(eachpoint(L, A))


### Intersection ###

# Determine whether two infinite lines intersect
function intersects(L₁::Line{2}, L₂::Line{2})
    return !iszero(cross2d(L₁.step, L₂.step)) || L₂.a ∈ L₁
end

# Determine whether two line segments intersect
#
# Adapted from:
#   - http://www.dcs.gla.ac.uk/~pat/52233/slides/Geometry1x1.pdf
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L246-L290
function intersects(L₁::LineSegment{2}, L₂::LineSegment{2})
    a, b = L₁.a, L₁.b
    c, d = L₂.a, L₂.b

    o₁ = orientation(a, b, c)
    o₂ = orientation(a, b, d)
    o₃ = orientation(c, d, a)
    o₄ = orientation(c, d, b)

    # General case: the endpoints of each segment lie on opposite sides of the other
    # segment's underlying line
    o₁*o₂ < 0 && o₃*o₄ < 0 && return true

    # Special cases: an endpoint lies on the other segment.
    return (iszero(o₁) && c ∈ L₁) ||
           (iszero(o₂) && d ∈ L₁) ||
           (iszero(o₃) && a ∈ L₂) ||
           (iszero(o₄) && b ∈ L₂)
end

# A segment intersects an infinite line if its endpoints are on opposite sides of the line,
# or at least one endpoint lies on it
function intersects(L::Line{2}, S::LineSegment{2})
    o₁ = orientation(L.a, L.a + L.step, S.a)
    o₂ = orientation(L.a, L.a + L.step, S.b)

    return o₁*o₂ <= 0
end

intersects(S::LineSegment{2}, L::Line{2}) = intersects(L, S)
