%% 1. Encabezado
:- encoding(utf8).
% Reemplace por el nombre real de su archivo principal (ver RNF8).
:- use_module(main_24422208_HaroMedina).
% Muestra "no válido: false" si la meta falla, como se espera de una operación
% no válida. Si la meta tiene éxito, muestra "INCORRECTO: debía fallar".
noValida(Meta) :-
    ( call(Meta)
    -> writeln("INCORRECTO: debía fallar")
    ; writeln("no válido: false")
    ).

%% 2. Herramientas (RF02)
% Predicados de las herramientas, de aridad 2: Entrada, Resultado.
resumir([A, B, C | _], [A, B, C]).
contar(Elementos, N) :- length(Elementos, N).

redactar([A, B, C | _], Texto) :-
    format(string(Texto), "~w ~w ~w. Saludos cordiales.", [A, B, C]).

planificar(N, Pasos) :-
    findall(Paso, (between(1, N, I), format(string(Paso), "paso ~w", [I])), Pasos).

sumar(Montos, Total) :- sum_list(Montos, Total).
revisar(Valor, Texto) :- format(string(Texto), "revisado: ~q", [Valor]).

herramientasScript(Resumir, Contar, Redactar, Planificar, Sumar, Revisar) :-
    herramienta("resumir", analista, 5, resumir, Resumir),
    herramienta("contar", analista, 8, contar, Contar),
    herramienta("redactar", comunicador, 8, redactar, Redactar),
    herramienta("planificar", orquestador, 4, planificar, Planificar),
    herramienta("sumar", ejecutor, 6, sumar, Sumar),
    herramienta("revisar", generico, 3, revisar, Revisar).


%% 3. Tareas (RF03)
informe(["las", "ventas", "suben", "diez", "por", "ciento", "este", "mes"]).
tareasScript(T1, T2, T3, T4, T5, T6) :-
    informe(I),
    tarea(1, "resumir el informe de ventas", analista, "resumir",
        I, 10, 2, T1),
    tarea(2, "correo a clientes con el resumen", comunicador, "redactar",
        resultado(1), 6, 1, T2),
    tarea(3, "plan de la reunión", orquestador, "planificar",
        3, 4, 1, T3),
    tarea(4, "total de la migración", ejecutor, "sumar",
        [120, 80, 45], 20, 3, T4),
    tarea(5, "contar palabras del informe", analista, "contar",
        I, 40, 2, T5),
    tarea(6, "control de calidad del plan", generico, "revisar",
        resultado(3), 5, 5, T6).

%% 4. Agentes (RF04)
agentesScript(Analista, Redactor, Orquestador, Ejecutor, Revisor) :-
    herramientasScript(Resumir, Contar, Redactar, Planificar, Sumar, Revisar),
    agente(1, "Analista", analista, [Resumir, Contar], 50, 2, Analista),
    agente(2, "Redactor", comunicador, [Redactar], 40, 3, Redactor),
    agente(3, "Orquestador", orquestador, [Planificar], 30, 2, Orquestador),
    agente(4, "Ejecutor", ejecutor, [Sumar], 25, 2, Ejecutor),
    agente(5, "Revisor", generico, [Revisar], 60, 1, Revisor).

%% 5. Inicio del script base (RF02 a RF04)
scriptBase :-
    herramientasScript(_, _, _, _, Sumar, _),
    herramientaPredicado(Sumar, PredSumar), call(PredSumar, [1, 2, 3], Seis),
    writeln(Seis), % 6
    tareasScript(T1, T2, T3, T4, T5, T6),
    tareaEstado(T1, E1), writeln(E1), % pendiente
    agentesScript(Analista, Redactor, Orquestador, Ejecutor, Revisor),

    %% 6. Plataforma inicial (RF05 y RF17)
    plataforma([Analista, Redactor, Orquestador, Ejecutor, Revisor],
        [T1, T2, T3, T4], 4, 1, P0),
    writeln("===== PLATAFORMA INICIAL ====="),
    imprimirPlataforma(P0, S0), write(S0), nl, % cola en orden 2, 3, 1, 4

    %% 7. Vínculos de supervisión (RF06)
    vincularAgentes(P0, 3, 1, P1),
    vincularAgentes(P1, 3, 2, P2),
    vincularAgentes(P2, 3, 4, P2b),
    vincularAgentes(P2b, 3, 5, P3),
    noValida(vincularAgentes(P3, 1, 3, _)), % el Analista no es orquestador

    %% 8. Encolado de tareas (RF07)
    encolarTarea(P3, T5, P3b),
    encolarTarea(P3b, T6, P4), % cola: 2, 3, 1, 5, 4, 6

    %% 9. Agentes por rol (RF08)
    agentesPorRol(P4, analista, Analistas),
    length(Analistas, NA), writeln(NA), % 2: Analista y Revisor (genérico)

    %% 10. Planificación de una tarea (RF09)
    planificarTarea(P4, 5, 2, _PPlan), % la tarea 5 se parte en 51 y 52
    noValida(planificarTarea(P4, 1, 20, _)), % Partes (20) > complejidad (10)  

    %% 11. Asignación, delegación y ejecución en el ciclo 0 (RF10, RF13 y RF11)
    % la tarea 2 espera el resultado de la 1
    noValida(asignarTarea(P4, 2, _)),
    % el Orquestador toma "plan de la reunión"
    asignarTarea(P4, 3, P5),
    % el Redactor no puede usar "planificar"
    noValida(delegarTarea(P5, 3, 2, _)),
    % el Orquestador gasta 2 (quedan 28)
    delegarTarea(P5, 3, 5, P6),
    % el Revisor gasta 3 + 4 + 0 = 7 (quedan 53)
    ejecutarTarea(P6, 3, P7),
    buscarTarea(P7, 3, Tarea3), tareaResultado(Tarea3, R3),
    writeln(R3), % revisado: 3
    writeln("===== TRAS EL PRIMER TRABAJO ====="),
    imprimirPlataforma(P7, S7), write(S7), nl,

    %% 12. Reflexión (RF12)
    noValida(reflexionarTarea(P7, 3, _)), % la tarea 3 está completada

    %% 13. Ciclos (RF14 y RF15)
    % ciclo 1, ver la traza (sección 19)
    ejecutarCiclo(P7, P8),
    ejecutarPlataforma(P8, PFinal), % ciclos 2, 3 y 4
    writeln("===== PLATAFORMA FINAL ====="),
    imprimirPlataforma(PFinal, SF), write(SF), nl,

    %% 14. Consulta de tareas (RF16)
    % ["las","ventas","suben"]
    consultarTarea(PFinal, 1, _, Res1), print(Res1), nl,
    % las ventas suben. Saludos cordiales.
    consultarTarea(PFinal, 2, _, Res2), writeln(Res2),
    % 8
    consultarTarea(PFinal, 52, _, Res52), writeln(Res52),
    % pendiente-sin resultado
    consultarTarea(PFinal, 4, E4, Res4), writeln(E4-Res4),
    % la tarea 5 se planificó y ya no existe
    noValida(consultarTarea(PFinal, 5, _, _)),
    findall(Id, consultarTarea(PFinal, Id, completada, _), Completadas),
    writeln(Completadas), % [2,3,1,51,52]

    %% 15. Tarea fallida por calidad y reflexión exitosa (semilla 4)
    plataforma([Analista], [T1], 3, 4, PC0),
    ejecutarCiclo(PC0, PCalidad),
    % ["las","ventas","suben"], tras reflexionar
    consultarTarea(PCalidad, 1, _, RC), print(RC), nl,

    %% 16. Reflexión que deja la tarea fallida (semilla 20)
    plataforma([Analista], [T1], 3, 20, PR0),
    ejecutarCiclo(PR0, PReflexion),
    % resultado insatisfactorio tras reflexionar
    consultarTarea(PReflexion, 1, _, RR), writeln(RR),
    % fin de scriptBase: esta línea nunca se comenta (RNF10)
    true.

%% 17. Sus propios ejemplos (RNF10)
% Agregue aquí sus herramientas y datos. Reemplace el hecho ejemplosPropios. por una
multiplicar([X | _ ],Resultado):- 
    Resultado is X * 100.
restar([A,B | _ ],Resultado):-
    Resultado is A - B.
promediar(Lista,Promedio):-
    sum_list(Lista,Suma),
    length(Lista,N),
    N > 0,
    Promedio is Suma/N.
dividir([A,B | _ ],Resultado):-
    B =\= 0,
    Resultado is A // B.
potencia([Base,Exp | _ ],Resultado):-
    Resultado is Base**Exp.
maximo([Lista,Max]):-
    max_list(Lista,Max).

% sola regla ejemplosPropios :- ... con al menos 3 ejemplos por RF, de RF02 a RF17.
ejemplosPropios:-
    
    %Herramientas
    herramienta("multiplicar",analista,4,multiplicar,H1),
    herramienta("restar",analista,5,restar,H2),
    herramienta("promediar",ejecutor,6,promediar,H3),
    herramienta("dividir",ejecutor,3,dividir,H4),
    herramienta("potencia",orquestador,4,potencia,H5),
    herramienta("maximo",generico,2,maximo,H6),

    %Tareas
    tarea(7,"calcular numero total de palabras",analista,"multiplicar",resultado(9),5,1,T7),
    tarea(8,"restar cantidad de palabras",analista,"restar",[1500,350],15,3,T8),
    tarea(9,"promediar cantidad de letras",ejecutor,"promediar",[5,4,6,9,6],10,2,T9).


    %Agentes
    %plataformas
    %Pendiente


%% 18. Ejecución del script
pruebas :- scriptBase, ejemplosPropios, writeln("===== FIN DEL SCRIPT =====").
:- initialization(pruebas, main).