## -*- texinfo -*-
## @deftypefn {} {@var{u} =} workshop_units ()
## List the known units.
##
## The result is a cell array with the unit name in the first column and the
## quantity it measures in the second.
##
## @example
## @group
## workshop_units ()(1,:)
##     @result{} @{ "Nm", "torque" @}
## @end group
## @end example
## @end deftypefn

function u = workshop_units ()

  u = unit_table ()(:,1:2);

endfunction

%!assert (columns (workshop_units ()), 2)
%!assert (rows (unique (workshop_units ()(:,1))), rows (workshop_units ()))
