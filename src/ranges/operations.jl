export subtract_range

# NOTE: we have some builtin range operations already:
#   - intersect/∩
#   - overlap(a, b) = !isempty(a ∩ b)
#   - containment (issubset/⊆)
#
# The present file complements these operations


# Subtract one range from another, and return a list of the remaining nonempty ranges
#
# This is similar to setdiff(::UnitRange, UnitRange), except this one is lazy, and it
# returns a RangeSet.
#
# Note that subtraction of ranges also work, e.g. `(5:7) - (1:3)`.
function subtract_range(a::UnitRange{T}, b::UnitRange{T}) where {T <: Integer}
    isempty(a) && return RangeSet{T}()
    isempty(b) && return RangeSet(a)

    r = a ∩ b
    isempty(r) && return RangeSet(a)

    Rs = UnitRange{T}[]

    # Retain the portions before and after the intersection
    first(a) < first(r) && push!(Rs, first(a):(first(r) - one(T)))
    last(r) < last(a) && push!(Rs, (last(r) + one(T)):last(a))

    return RangeSet(Rs)
end
