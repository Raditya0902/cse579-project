% ------------------------------------------------------------
% Insurance Referee Assignment — HARD CONSTRAINTS (CORRECTED)
% ------------------------------------------------------------
% Input predicates (from instances):
%   referee(R, Kind, MaxDailyMinutes, PrevWorkload, PrevPayment).
%     % Kind is i|e or internal|external (both supported)
%   case(CaseId, Type, EffortMinutes, Damage, Postcode, Payment).
%   prefRegion(Ref, Postcode, Pref).   % Pref in {0,1,2,3}; 0 = not allowed
%   prefType(Ref, Type, Pref).         % Pref in {0,1,2,3}; 0 = not allowed
%   externalMaxDamage(MaxDamage).      % single fact

% ---- Tag helpers: accept both token styles ----
is_internal(R) :- referee(R,i,_,_,_).
is_internal(R) :- referee(R,internal,_,_,_).
is_external(R) :- referee(R,e,_,_,_).
is_external(R) :- referee(R,external,_,_,_).

% ---- Positive permissions only (0 means not allowed) ----
allowed_region(R,Post) :- prefRegion(R,Post,P), P > 0.
allowed_type(R,T)      :- prefType(R,T,P),     P > 0.

% ---- Externals blocked if damage strictly exceeds the threshold ----
forbidden_damage(C,R) :-
  is_external(R),
  case(C,_,_,Dam,_,_),
  externalMaxDamage(DMax),
  Dam > DMax.

% ---- Candidate referee-case pairs must satisfy all hard gates ----
allowed(R,C) :-
  case(C,T,_,_,Post,_),
  allowed_region(R,Post),
  allowed_type(R,T),
  not forbidden_damage(C,R).

% ---- Exactly one referee per case ----
1 { assign(C,R) : referee(R,_,_,_,_), allowed(R,C) } 1 :- case(C,_,_,_,_,_).

% ---- Calculate assigned effort per referee ----
assignedEffort(R,EffSum) :- 
  referee(R,_,_,_,_),
  EffSum = #sum { Eff,C : assign(C,R), case(C,_,Eff,_,_,_) }.

% ---- Add previous workload to get total effort ----
totalEffort(R,Total) :-
  referee(R,_,_,PrevWork,_),
  assignedEffort(R,EffSum),
  Total = EffSum + PrevWork.

% ---- Total workload must not exceed max ----
:- referee(R,_,Max,_,_), totalEffort(R,Total), Total > Max.

#show assign/2.
