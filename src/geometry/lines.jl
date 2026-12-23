export Line, LineSegment
export eachpoint, points_on_line
export intersects, intersection_point, points_of_intersection
export rasterise_line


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
#
# Adapted from:
#   - github.com/jakewilliami/advent-of-code/blob/ed617db6/2024/day08/day08.jl#L36-L70
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L304-L361
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L422-L474
#
# See also:
#   - wikipedia.org/wiki/Slab_method
#   - wikipedia.org/wiki/Liang–Barsky_algorithm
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

# Calculate the unique intersection of two lines
#
# wikipedia.org/wiki/Line–line_intersection#Given_two_points_on_each_line_segment
#
# Adapted from:
#   - github.com/jakewilliami/advent-of-code/blob/10835301/2026/day07/day07.jl#L255-L266
#       (this was a problem for which I got help from a clanker, as I'm not overly familiar
#        with these line intersection algorithms)
function _intersection_point(
    a::Point{2}, r::CartesianIndex{2},
    b::Point{2}, s::CartesianIndex{2}
)
    denom = cross2d(r, s)

    # Parallel or coincident lines have no unique intersection
    iszero(denom) && return nothing

    t = cross2d(b - a, s) // denom

    return Tuple(a) .+ t .* Tuple(r)
end

intersection_point(L₁::Line{2}, L₂::Line{2}) =
    _intersection_point(L₁.a, L₁.step, L₂.a, L₂.step)

# Find the distinct endpoints of either segment that lie on both segments
function _shared_endpoints(L₁::LineSegment{2}, L₂::LineSegment{2})
    return Set{Point{2}}(
        p for p in (L₁.a, L₁.b, L₂.a, L₂.b)
        if p ∈ L₁ && p ∈ L₂
    )
end

# Find the unique intersection point of two segments, if one exists.  Returns a
# RationalPoint{N} or Nothing if no unique intersection exists
function intersection_point(L₁::LineSegment{2}, L₂::LineSegment{2})
    intersects(L₁, L₂) || return nothing

    p = _intersection_point(
        L₁.a, L₁.b - L₁.a,
        L₂.a, L₂.b - L₂.a
    )

    !isnothing(p) && return p

    # Collinear or "degenerate" segments intersect at a unique point if exactly one distinct
    # endpoint belongs to both segments
    P = _shared_endpoints(L₁, L₂)

    return isone(length(P)) ? Tuple(only(P)) .// 1 : nothing
end

function intersection_point(L::Line{2}, S::LineSegment{2})
    intersects(L, S) || return nothing

    # A degenerate segment represents a single point
    S.a == S.b && return Tuple(S.a) .// 1

    return _intersection_point(L.a, L.step, S.a, S.b - S.a)
end

intersection_point(S::LineSegment{2}, L::Line{2}) =
    intersection_point(L, S)

# Return a singleton vector if the intersection has integral coordinates
function _lattice_intersection(p::RationalPoint{N}) where {N}
    is_lattice_point(p) || return Point{N}[]

    return [lattice_point(p)]
end

# Find all lattice points shared by two line segments
function points_of_intersection(L₁::LineSegment{2}, L₂::LineSegment{2})
    p = intersection_point(L₁, L₂)

    !isnothing(p) && return _lattice_intersection(p)

    # Determine the endpoints of any overlapping portion
    P = _shared_endpoints(L₁, L₂)
    isempty(P) && return Point{2}[]

    a, b = extrema(P)

    return points_on_line(LineSegment(a, b))
end

function points_of_intersection(L::Line{2}, S::LineSegment{2})
    p = intersection_point(L, S)

    !isnothing(p) && return _lattice_intersection(p)

    # If both endpoints belong to L, the entire segment belongs to L
    return S.a ∈ L && S.b ∈ L ? points_on_line(S) : Point{2}[]
end

points_of_intersection(S::LineSegment{2}, L::Line{2}) =
    points_of_intersection(L, S)


### Raterisation (Bresenham's Algorithm) ###

# Rasterise a line segment using Bresenham's line algorithm.
#
# Use this function when approximating a continuous line on a discrete grid, rather than
# finding all the lattice points that lie exactly on it (which is handled by points_on_line).
#
# Adapted from:
#   - wikipedia.org/wiki/Bresenham's_line_algorithm
#   - github.com/jakewilliami/advent-of-code/blob/ad0740ed/2021/day05/day05.rs#L292-L361
function rasterise_line(L::LineSegment{2})
    a, b = L.a, L.b
    δ = b - a

    # Identify the dominant axis (the one with the greater displacement)
    major = abs(δ[1]) >= abs(δ[2]) ? 1 : 2
    minor = 3 - major

    # Always traverse the dominant axis in increasing order
    reversed = a[major] > b[major]
    if reversed
        a, b = b, a
    end

    n = b[major] - a[major]
    m = abs(b[minor] - a[minor])
    s = sign(b[minor] - a[minor])

    # Initial decision variable
    D = 2m - n
    y = a[minor]

    P = Point{2}[]
    sizehint!(P, n + 1)

    for x in a[major]:b[major]
        push!(P, major == 1 ? Point(x, y) : Point(y, x))

        # Advance along the minor axis if the approximation error warrants it
        if D > 0
            y += s
            D -= 2n
        end

        D += 2m
    end

    # Preserve the direction of the original segment
    reversed && reverse!(P)

    return P
end
