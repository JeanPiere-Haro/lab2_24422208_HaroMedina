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
maximo(Lista,Max):-
    max_list(Lista,Max).
doble(N,Resultado):-
    Resultado is N*2.

% sola regla ejemplosPropios :- ... con al menos 3 ejemplos por RF, de RF02 a RF17.
ejemplosPropios:-
    
    %RF02 - Herramientas
    herramienta("multiplicar",analista,4,multiplicar,H1),
    herramienta("restar",analista,5,restar,H2),
    herramienta("promediar",ejecutor,6,promediar,H3),
    herramienta("dividir",ejecutor,3,dividir,H4),
    herramienta("potencia",orquestador,4,potencia,H5),
    herramienta("maximo",generico,2,maximo,H6),
    herramienta("doble",comunicador,3,doble,H7),
    %RF03 - Tareas
    tarea(7,"calcular numero total de palabras",analista,"multiplicar",[7],5,1,T7),
    tarea(8,"restar cantidad de palabras",analista,"restar",[1500,350],15,3,T8),
    tarea(9,"promediar cantidad de letras",ejecutor,"promediar",[4,6,5,9,6],10,2,T9),
    
    tarea(10,"restar simbolo",analista,"restar",[500,120],8,4,T10),
    tarea(11,"promediar mensual",ejecutor,"promediar",[10,20,30],12,5,T11),
    tarea(12,"multiplicar base",analista,"multiplicar",[5],4,1,T12),
    tarea(13,"duplicar promedio",comunicador,"doble",resultado(9),6,3,T13),



    %RF04 - Agentes
    agente(14,"Analista de datos",analista,[H1,H2],50,3,AnalistaDatos),
    agente(15,"Ejecutor matematico",ejecutor,[H3,H4],40,2,EjecutorMat),
    agente(16,"Jefe de operaciones",orquestador,[H5],60,5,JefeOp),
    agente(17,"Asistente ",generico,[H6],35,2,Asistente),
    agente(18,"Redactor numerico",comunicador,[H7],45,2,RedactorNum),


    %RF05 - Plataforma
    plataforma([AnalistaDatos,EjecutorMat,JefeOp,Asistente,RedactorNum],[T9,T8,T7,T13],6,42,MiPlat1),

    plataforma([EjecutorMat],[T9],3,15,MiPlatOpcional),

    plataforma([AnalistaDatos,JefeOp],[],5,99,MiPlatSinTareas),
    
    %RF06 - Vinculación de agentes
    vincularAgentes(MiPlat1,16,14,MiPlatVinc1),
    vincularAgentes(MiPlatVinc1,16,15,MiPlatVinc2),
    vincularAgentes(MiPlatVinc2,16,17,MiPlatVinc3),
    vincularAgentes(MiPlatVinc3,16,18,MiPlatVinc4),
    % Caso no válido
    noValida(vincularAgentes(MiPlatVinc4,16,14,_)),

    %RF07 - Encolar tarea

    encolarTarea(MiPlatVinc4,T10,MiPlatEnc1),
    encolarTarea(MiPlatEnc1,T11,MiPlatEnc2),
    encolarTarea(MiPlatEnc2,T12,MiPlatEnc3),

    %RF08 - Agentes por rol
    agentesPorRol(MiPlatEnc3,orquestador,OrquestadoresMat),
    agentesPorRol(MiPlatEnc3,analista,AnalistasMat),
    agentesPorRol(MiPlatEnc3,ejecutor,EjecutoresMat),

    length(OrquestadoresMat,2), % Debe ser de largo 2 (JefeOp y Asistente)
    length(AnalistasMat,2), % Debe ser de largo 2 (AnalistaDatos y Asistente)
    length(EjecutoresMat,2), % Debe ser de largo 2 (EjecutorMat + Asistente)

    % RF09 - Planificar tarea
    tarea(14,"resta grande",analista,"restar",[1000,500],25,1,T14),
    tarea(15,"promedio grande",ejecutor,"promediar",[1,2,3],45,2,T15),
    tarea(16,"proyeccion grande",analista,"multiplicar",[8,8],30,3,T16),

    encolarTarea(MiPlatEnc3,T14,MiPlatEnc4),
    encolarTarea(MiPlatEnc4,T15,MiPlatEnc5),
    encolarTarea(MiPlatEnc5,T16,MiPlatEnc6),

    planificarTarea(MiPlatEnc6,14,2,MiPlatPlan1),
    planificarTarea(MiPlatPlan1,15,3,MiPlatPlan2),
    planificarTarea(MiPlatPlan2,16,2,MiPlatPlan3),

    % RF10 - Asignar tarea
    asignarTarea(MiPlatPlan3,12,MiPlatAsig1),
    asignarTarea(MiPlatPlan3,11,MiPlatAsig2),
    asignarTarea(MiPlatPlan3,10,MiPlatAsig3),

    % RF11 - Ejecutar tarea
    ejecutarTarea(MiPlatAsig1,12,MiPlatEjec1),
    ejecutarTarea(MiPlatAsig2,11,_MiPlatEjec2),
    ejecutarTarea(MiPlatAsig3,10,MiPlatEjec3),

    % RF12 - Reflexionar tarea
    tarea(17,"resta muy grande",analista,"restar",[100,50],15,1,T17),

    plataforma([AnalistaDatos],[T17],4,13,PlatRef1),
    asignarTarea(PlatRef1,17,PlatRefAsig),
    ejecutarTarea(PlatRefAsig,17,PlatRefFallida),
    reflexionarTarea(PlatRefFallida,17,_MiPlatRef1),

    noValida(reflexionarTarea(MiPlatEjec1,12,_)),
    noValida(reflexionarTarea(MiPlatEjec3,11,_)),

    

    % RF13 - Delegar tarea
    tarea(18,"operacion de jefe",orquestador,"potencia",[2,4],2,1,T18),
    encolarTarea(MiPlatVinc4,T18,PlatDel1),
    asignarTarea(PlatDel1,18,PlatDelAsig),
    delegarTarea(PlatDelAsig,18,17,_MiPlatDel1), % Válido

    noValida(delegarTarea(PlatDelAsig,18,15,_)),
    noValida(delegarTarea(PlatDelAsig,18,14,_)),

    % RF14 - Ejecutar ciclo
    ejecutarCiclo(MiPlatVinc4,MiPlatC1),
    ejecutarCiclo(MiPlatC1,MiPlatC2),
    ejecutarCiclo(MiPlatC2,MiPlatC3),

    % RF15 - Ejecutar Plataforma
    ejecutarPlataforma(MiPlatC3,MiPlatFin1),
    ejecutarPlataforma(MiPlatOpcional,_MiPlatFin2),
    ejecutarPlataforma(MiPlatSinTareas,_MiPlatFin3),

    % RF16 - Consultar tarea
    consultarTarea(MiPlatFin1,7,completada,700),
    consultarTarea(MiPlatFin1,9,completada,6),
    consultarTarea(MiPlatFin1,13,completada,12),


    % RF17 - Imprimir plataforma
	% Nota para informe, se tuvieron que hacer muchas correcciones al momento de hacer mis ejemplos propios.
    % Nota para informe, se re adaptaron algunos ejemplos propios del laboratorio de scheme para este laboratorio
    % Nota para informe, se añadió validación de parametros a los TDA'S

    writeln("==== MI PLATAFORMA ===="),nl,
    writeln("==== ESTADO INICIAL ===="),
    imprimirPlataforma(MiPlat1,StrIni),
    write(StrIni),nl,

    writeln("==== ESTADO INTERMEDIO ===="),
    imprimirPlataforma(MiPlatC2,StrMed),
    write(StrMed),nl,

    writeln("==== ESTADO FINAL ===="),
    imprimirPlataforma(MiPlatFin1,StrFin),
    write(StrFin),nl.




%% 18. Ejecución del script
pruebas :- scriptBase, ejemplosPropios, writeln("===== FIN DEL SCRIPT =====").
:- initialization(pruebas, main).