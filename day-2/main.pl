:- initialization main.

main :-
  open_program(Program),
  travel_distance(r, Program, Distance),
  writeln(Distance),
  rearrangeable_travel_distance(Program, RDistance),
  writeln(RDistance).

open_program(Program) :-
  open('data.txt', read, Stream),
  read_line_to_string(Stream, Line),
  close(Stream),
  atom_chars(Line, Program).

next_color(r, o).
next_color(o, y).
next_color(y, g).
next_color(g, b).
next_color(b, v).
next_color(v, r).

% A Solution
steps_until(From, To, 1) :-
  next_color(From, To),
  !.
steps_until(From, To, Result) :-
  next_color(From, Mid),
  steps_until(Mid, To, Intermediate),
  Result is Intermediate + 1.

travel_distance(_, [], 0) :- !.
travel_distance(Curr, [Target|Targets], Result) :-
  steps_until(Curr, Target, ResultA),
  travel_distance(Target, Targets, ResultB),
  Result is ResultA + ResultB.

% B Solution
rearrangeable_travel_distance(Targets, Result) :-
  length(Targets, Len),
  Result is 6 * Len - 5.
