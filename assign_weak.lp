% ------------------------------------------------------------
% Insurance Referee Assignment — WEAK CONSTRAINTS (safe & optimal)
% Combine WITH assign_hard.lp
% ------------------------------------------------------------

% ------- A) Prefer internal (minimize external payments) -------
:~ assign(C,R), is_external(R), case(C,_,_,_,_,Pay). [16*Pay@1000]

% ------- B) Balance externals’ OVERALL payments (prev + assigned) -------
has_external :- is_external(_).

pay_assigned(R,S) :-
  is_external(R),
  #sum { Pay,C : assign(C,R), case(C,_,_,_,_,Pay) } = S.

overall_payment(R,OP) :-
  is_external(R),
  referee(R,_,_,_,PrevPay),
  pay_assigned(R,S),
  OP = PrevPay + S.

n_ext(N) :- #count { R : is_external(R) } = N.
total_overall_ext_pay(T) :- #sum { OP,R : overall_payment(R,OP) } = T.

avg_overall_ext_pay(A) :-
  has_external,
  n_ext(N), N > 0,
  total_overall_ext_pay(T),
  A = T / N.

pay_dev(R,D) :-
  has_external,
  overall_payment(R,OP), avg_overall_ext_pay(A),
  OP >= A, D = OP - A.
pay_dev(R,D) :-
  has_external,
  overall_payment(R,OP), avg_overall_ext_pay(A),
  OP <  A, D = A - OP.
:~ pay_dev(R,D). [7*D@1000]

% ------- C) Balance OVERALL workloads (prev + assigned) for all refs -------
ass_workload(R,S) :-
  referee(R,_,_,_,_),
  #sum { Eff,C : assign(C,R), case(C,_,Eff,_,_,_) } = S.

overall_workload(R,OW) :-
  referee(R,_,_,PrevWork,_),
  ass_workload(R,S),
  OW = PrevWork + S.

n_ref(N) :- #count { R : referee(R,_,_,_,_) } = N.
total_overall_work(T) :- #sum { OW,R : overall_workload(R,OW) } = T.

avg_workload(A) :-
  n_ref(N), N > 0,
  total_overall_work(T),
  A = T / N.

work_dev(R,D) :- overall_workload(R,OW), avg_workload(A), OW >= A, D = OW - A.
work_dev(R,D) :- overall_workload(R,OW), avg_workload(A), OW <  A, D = A - OW.
:~ work_dev(R,D). [9*D@1000]

% ------- D) Prefer higher TYPE preferences (3 best … 1 worst) -------
type_cost(C,R,Cst) :-
  assign(C,R),
  case(C,T,_,_,_,_),
  prefType(R,T,P), P > 0,
  Cst = 3 - P.
:~ type_cost(C,R,Cst). [34*Cst@1000]

% ------- E) Prefer higher REGION preferences (3 best … 1 worst) -------
region_cost(C,R,Cst) :-
  assign(C,R),
  case(C,_,_,_,Post,_),
  prefRegion(R,Post,P), P > 0,
  Cst = 3 - P.
:~ region_cost(C,R,Cst). [34*Cst@1000]

% --- Tie-break (only after A–E tie) ---
max_ref(M)  :- #max { R : referee(R,_,_,_,_) } = M.
max_case(CM):- #max { C : case(C,_,_,_,_,_) } = CM.

% 1) Make the largest-case preference the TOP tie-break:
:~ assign(C,R), C = CM, max_case(CM), max_ref(M). [ (M - R) @ 999 ]

% 2) Then break remaining cases (prefer smaller R); choose order you like:
%    If you want larger case-ids to be broken first, use @C
:~ assign(C,R), C != CM, max_case(CM). [ R @ C ]

#show assign/2.