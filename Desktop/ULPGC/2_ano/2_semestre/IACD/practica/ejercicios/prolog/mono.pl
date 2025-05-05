% Tamaño del tablero
tamano(5).

% Movimiento en el tablero
mover((I, J), norte, (I2, J)) :- I > 0, I2 is I - 1.
mover((I, J), sur,   (I2, J)) :- tamano(N), I < N - 1, I2 is I + 1.
mover((I, J), este,  (I, J2)) :- tamano(N), J < N - 1, J2 is J + 1.
mover((I, J), oeste, (I, J2)) :- J > 0, J2 is J - 1.

% Verifica que una posición está dentro del tablero
dentro_tablero((I, J)) :-
    tamano(N),
    I >= 0, I < N,
    J >= 0, J < N.

% ACCIONES POSIBLES

% Caminar (no pisa la caja para no bloquearse)
accion(estado(M, C, on-floor, no, P), caminar(D), estado(M2, C, on-floor, no, P)) :-
    mover(M, D, M2),
    M2 \= C,
    dentro_tablero(M2).

% Empujar (solo si el mono está junto a la caja en dirección opuesta)
accion(estado(M, C, on-floor, no, P), empujar(D), estado(C, C2, on-floor, no, P)) :-
    mover(M, D, C),
    mover(C, D, C2),
    dentro_tablero(C2),
    C2 \= C.

% Subirse a la caja
accion(estado(M, M, on-floor, no, P), subir, estado(M, M, on-box, no, P)).

% Agarrar el plátano si está en la misma celda sobre la caja
accion(estado(P, P, on-box, no, P), agarrar, estado(P, P, on-box, yes, P)).

% Estado final: mono tiene el plátano
estado_final(estado(_, _, _, yes, _)).

% PLANIFICADOR BFS

% Punto de entrada
plan_inicial(EstadoInicial, Plan) :-
    bfs([[EstadoInicial, []]], [], Plan).

% Caso éxito
bfs([[Estado, Acciones] | _], _, Plan) :-
    estado_final(Estado),
    reverse(Acciones, Plan).

% Expansión de nodos
bfs([[Estado, Acciones] | Resto], Visitados, Plan) :-
    findall(
        [NuevoEstado, [Act | Acciones]],
        (
            accion(Estado, Act, NuevoEstado),
            \+ member(NuevoEstado, Visitados),
            \+ member([NuevoEstado, _], Resto)
        ),
        Nuevos
    ),
    append(Resto, Nuevos, NuevaFrontera),
    bfs(NuevaFrontera, [Estado | Visitados], Plan).
