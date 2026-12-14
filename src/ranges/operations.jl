export subtract_range

# NOTE: this file contains some operations on UnitRanges, though some exist already:
#   - intersect/∩
#   - overlap(a, b) = !isempty(a ∩ b)
#   - containment (issubset/⊆)
#
# However, we also define operations on our custom RangeSet type.  Additionally, if
# you perform an operation with a RangeSet and UnitRange, the result should promote
# to a UnitRange.


function Base.union!(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer}
    A === B && return A

    append!(A.ranges, B.ranges)
    consolidate_ranges!(A.ranges)
    return A
end

function Base.union!(S::RangeSet{T}, r::UnitRange{T}) where {T <: Integer}
    push!(S.ranges, r)
    consolidate_ranges!(S.ranges)
    return S
end

Base.union(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer} =
    union!(copy(A), B)

function Base.intersect(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer}
    Rs = UnitRange{T}[]
    i, j = 1, 1

    while i <= length(A.ranges) && j <= length(B.ranges)
        a, b = A.ranges[i], B.ranges[j]

        r = a ∩ b
        isempty(r) || push!(Rs, r)

        # Advance past whichever range ends first, as it cannot intersect any subsequent
        # ranges in the other set
        if last(a) <= last(b)
            i += 1
        else
            j += 1
        end
    end

    return RangeSet(Rs)
end

function Base.setdiff(A::RangeSet{T}, B::RangeSet{T}) where {T <: Integer}
    Rs = UnitRange{T}[]
    j = 1

    for a in A.ranges
        lo, hi = extrema(a)
        exhausted = false

        while j <= length(B.ranges)
            b = B.ranges[j]

            # Skip ranges that end before the remaining portion of a
            if last(b) < lo
                j += 1
                continue
            end

            # No subsequent range in B can overlap a
            first(b) > hi && break

            # Retain the uncovered portion before b
            lo < first(b) && push!(Rs, lo:(first(b) - one(T)))

            # The remainder of a is covered by b.  Retain b for the next iteration, as it
            # may also overlap subsequent ranges in A
            if last(b) >= hi
                exhausted = true
                break
            end

            # Continue subtracting from the remaining portion of a
            lo = last(b) + one(T)
            j += 1
        end

        # Retain any remaining uncovered portion of a
        exhausted || push!(Rs, lo:hi)
    end

    return RangeSet(Rs)
end

### Promotion Operations ###

# Promote UnitRanges in operations

Base.union(A::RangeSet{T}, b::UnitRange{T}) where {T <: Integer} =
    union(A, RangeSet(b))
Base.union(a::UnitRange{T}, B::RangeSet{T}) where {T <: Integer} =
    union(RangeSet(a), B)

Base.intersect(A::RangeSet{T}, b::UnitRange{T}) where {T <: Integer} =
    intersect(A, RangeSet(b))
Base.intersect(a::UnitRange{T}, B::RangeSet{T}) where {T <: Integer} =
    intersect(RangeSet(a), B)

Base.setdiff(A::RangeSet{T}, b::UnitRange{T}) where {T <: Integer} =
    setdiff(A, RangeSet(b))
Base.setdiff(a::UnitRange{T}, B::RangeSet{T}) where {T <: Integer} =
    setdiff(RangeSet(a), B)


# Subtract one range from another, and return a list of the remaining nonempty ranges
#
# This is similar to setdiff(::UnitRange, UnitRange), except this one is lazy, and it
# returns a RangeSet.  This function actually dispatches to setdiff(::RangeSet, UnitRange)
# which we define elsewhere.
#
# Note that subtraction of ranges also work, e.g. `(5:7) - (1:3)`.
subtract_range(a::UnitRange{T}, b::UnitRange{T}) where {T <: Integer} =
    setdiff(RangeSet(a), b)
