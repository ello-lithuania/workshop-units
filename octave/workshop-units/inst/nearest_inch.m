## -*- texinfo -*-
## @deftypefn {} {@var{s} =} nearest_inch (@var{mm})
## @deftypefnx {} {@var{s} =} nearest_inch (@var{mm}, @var{denominator})
## Nearest inch fraction for a size in millimetres.
##
## @var{denominator} is the finest fraction, a power of two up to 1024.  One size
## gives a string, several give a cell array of strings.
##
## @example
## @group
## nearest_inch (38.1)
##     @result{} 1 1/2
## @end group
## @end example
## @end deftypefn

function s = nearest_inch (mm, denominator = 64)

  if (nargin < 1)
    print_usage ();
  endif
  if (! isnumeric (mm) || any (! isfinite (mm(:))) || any (mm(:) < 0))
    error ("nearest_inch: MM must be zero or more");
  endif
  if (! (isscalar (denominator) && any (denominator == 2 .^ (0:10))))
    error ("nearest_inch: DENOMINATOR must be a power of two up to 1024");
  endif

  s = arrayfun (@(x) one_size (x, denominator), mm, "UniformOutput", false);
  if (isscalar (s))
    s = s{1};
  endif

endfunction

function s = one_size (mm, denominator)
  n = round (mm / 25.4 * denominator);
  whole = floor (n / denominator);
  rest = n - whole * denominator;
  if (rest == 0)
    s = sprintf ("%d", whole);
    return;
  endif
  d = gcd (rest, denominator);
  s = sprintf ("%d/%d", rest / d, denominator / d);
  if (whole > 0)
    s = sprintf ("%d %s", whole, s);
  endif
endfunction

%!assert (nearest_inch (13), "33/64")
%!assert (nearest_inch ([38.1 25.4 0]), {"1 1/2", "1", "0"})
%!assert (nearest_inch (13, 8), "1/2")
%!error <power of two> nearest_inch (5, 10)
%!error <zero or more> nearest_inch (-1)
