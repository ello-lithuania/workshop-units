## -*- texinfo -*-
## @deftypefn {} {@var{y} =} convert_unit (@var{x}, @var{from}, @var{to})
## Convert between workshop units.
##
## @var{from} and @var{to} are unit names as listed by @code{workshop_units}.
## Upper and lower case do not matter.  Both units must measure the same quantity.
##
## @example
## @group
## convert_unit (110, "Nm", "lbf.ft")
##     @result{} 81.132
## @end group
## @end example
## @end deftypefn

function y = convert_unit (x, from, to)

  if (nargin < 3)
    print_usage ();
  endif
  if (! isnumeric (x))
    error ("convert_unit: X must be numeric");
  endif

  table = unit_table ();
  a = find_unit (table, from);
  b = find_unit (table, to);
  if (! strcmp (table{a,2}, table{b,2}))
    error ("convert_unit: cannot convert %s to %s", table{a,2}, table{b,2});
  endif
  y = x * table{a,3} / table{b,3};

endfunction

function k = find_unit (table, name)
  if (! ischar (name) || isempty (name))
    error ("convert_unit: a unit must be given by its name");
  endif
  k = find (strcmp (table(:,1), name));
  if (isempty (k))
    k = find (strcmpi (table(:,1), name));
  endif
  if (numel (k) != 1)
    error ("convert_unit: unknown unit '%s'", name);
  endif
endfunction

%!assert (convert_unit (1, "lbf.ft", "Nm"), 1.3558179483314, 1e-12)
%!assert (convert_unit (1, "bar", "psi"), 14.503773773, 1e-8)
%!assert (convert_unit ([1 2], "mpa", "bar"), [10 20], 1e-9)
%!assert (convert_unit (1, "in", "mm"), 25.4, 1e-12)
%!error <cannot convert pressure to torque> convert_unit (1, "bar", "Nm")
%!error <unknown unit> convert_unit (1, "bar", "xyz")
