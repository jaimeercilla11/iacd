room_size(5).

dir(north, -1, 0).
dir(south, 1, 0).
dir(east, 0, 1).
dir(west, 0, -1).

move(state(Mi, Mj, Ci, Cj, on_floor, no), walk(D), state(Mi2, Mj2, Ci, Cj, on_floor, no)) :-
    dir(D, Di, Dj),
    Mi2 is Mi + Di,
    Mj2 is Mj + Dj,
    room_size(N),
    Mi2 >= 0, Mi2 < N,
    Mj2 >= 0, Mj2 < N,
    (Mi2 \= Ci; Mj2 \= Cj).

move(state(Mi, Mj, Ci, Cj, on_floor, no), push(D), state(Ci2, Cj2, Ci2, Cj2, on_floor, no)) :-
    dir(D, Di, Dj),
    Mi is Ci - Di,
    Mj is Cj - Dj,
    Ci2 is Ci + Di,
    Cj2 is Cj + Dj,
    room_size(N),
    Ci2 >= 0, Ci2 < N,
    Cj2 >= 0, Cj2 < N.

move(state(Mi, Mj, Mi, Mj, on_floor, no), climb, state(Mi, Mj, Mi, Mj, on_box, no)).

move(state(Mi, Mj, Ci, Cj, on_box, no), down, state(Mi, Mj, Ci, Cj, on_floor, no)).

move(state(I, J, I, J, on_box, no), grasp, state(I, J, I, J, on_box, yes)) :-
    banana_position(I, J).

goal_state(state(I, J, I, J, on_box, yes)) :-
    banana_position(I, J).

solve([Mi, Mj], [Ci, Cj], [Bi, Bj], Plan) :-
    asserta(banana_position(Bi, Bj)),
    Initial = state(Mi, Mj, Ci, Cj, on_floor, no),
    bfs([[Initial, []]], [], RevPlan),
    reverse(RevPlan, Plan),
    format('Plan encontrado: ~w~n', [Plan]),
    retract(banana_position(Bi, Bj)).

bfs([[State, Actions] | _], _, Actions) :-
    goal_state(State).

bfs([[State, Actions] | Rest], Visited, Plan) :-
    findall([NewState, [Action | Actions]],
        (move(State, Action, NewState),
         \+ member(NewState, Visited)),
        NewStates),
    append(Rest, NewStates, Queue),
    bfs(Queue, [State | Visited], Plan).
