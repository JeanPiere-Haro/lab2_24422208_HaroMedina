:- module(plataforma_24422208_HaroMedina, [
    plataforma/5,plataformaAgentes/2,plataformaTareas/2,plataformaMaxCiclos/2,
    plataformaSeed/2,plataformaCicloActual/2,plataformaHistorial/2,esPlataforma/1,
    vincularAgentes/4,encolarTarea/3,agentesPorRol/3,planificarTarea/4,asignarTarea/3,
    ejecutarTarea/3,reflexionarTarea/3,delegarTarea/4,ejecutarCiclo/2,ejecutarPlataforma/2,consultarTarea/4,
    imprimirPlataforma/2,buscarTarea/3
    ]).

:- use_module(tarea_24422208_HaroMedina).
:- use_module(agente_24422208_HaroMedina).
:- use_module(herramienta_24422208_HaroMedina).

% Roles de agente. Solo el orquestador puede supervisar.
roles([orquestador, analista, comunicador, ejecutor, generico]).
rol(R) :- roles(Rs), member(R, Rs).
% Estados de un agente y de una tarea
estadosAgente([disponible, ocupado, agotado]).
estadosTarea([pendiente, asignada, completada, fallida]).
% Constantes de la plataforma
umbralCalidad(20).       % bajo este valor la respuesta es insatisfactoria
complejidadMaxima(20).   % sobre este valor una tarea se planifica en subtareas
costoDelegacion(2).      % tokens que gasta el agente que delega
% Generador pseudoaleatorio puro: relaciona cada Xn con un único Xn1
randomPuro(Xn, Xn1) :- Xn1 is (Xn * 1103515245 + 12345) mod 2147483648.
% Calidad de una respuesta: entero entre 0 y 99.
% Simula que un LLM a veces responde mal.
% Intento es 1 en la ejecución y 2 en la reflexión.
% Con esta fórmula, la reflexión también puede dejar la tarea fallida.
calidad(Seed, IdTarea, Ciclo, Intento, Q) :-
    X is Seed * (IdTarea + 2 * Ciclo + Intento) + IdTarea,
    randomPuro(X, R),
    Q is (R // 65536) mod 100.












% RF05 TDA Plataforma
% Descripción: Relaciona agentes,tareas,máximo de ciclos y semillas con la plataforma. Las tareas quedan en la cola, y la plataforma guarda el ciclo actual y el historial.
% Dom: Agentes(lista de agentes) X Tareas(lista de tareas) X MaxCiclos(int mayor que 0) X Seed(int mayor que 0) 
% Rec: Plataforma(plataforma)
% Estrategia: No aplica

plataforma(Agentes,Tareas,MaxCiclos,Seed,Plataforma):-
    paresPrioridad(Tareas,Pares),
    keysort(Pares,ParesOrdenados),
    extraerTareas(ParesOrdenados,TareasOrdenadas),
    Plataforma = [Agentes,TareasOrdenadas,MaxCiclos,Seed,0,[]],
    
    % Validacion de parametros
    esPlataforma(Plataforma).


%SELECTORES

% Descripción: relaciona una plataforma con su lista de agentes.
% Dom: Plataforma(plataforma)
% Rec: Agentes(lista)
% Estrategia: No aplica
plataformaAgentes([Agentes | _],Agentes).


% Descripción: relaciona una plataforma con su cola de tareas.
% Dom: Plataforma(plataforma)
% Rec: Tareas(lista)
% Estrategia: No aplica
plataformaTareas([_, Tareas | _ ],Tareas).


% Descripción: relaciona una plataforma con su cantidad máxima de ciclos.
% Dom: Plataforma(plataforma)
% Rec: MaxCiclos(int)
% Estrategia: No aplica
plataformaMaxCiclos([_,_,MaxCiclos | _ ],MaxCiclos).

% Descripción: relaciona una plataforma con su seed.
% Dom: Plataforma(plataforma)
% Rec: Seed(int)
% Estrategia: No aplica
plataformaSeed([_,_,_,Seed | _ ],Seed).

% Descripción: relaciona una plataforma con su ciclo actual.
% Dom: Plataforma(plataforma)
% Rec: CicloActual(int)
% Estrategia: No aplica
plataformaCicloActual([_,_,_,_,CicloActual | _ ],CicloActual).

% Descripción: relaciona una plataforma con su historial.
% Dom: Plataforma(plataforma)
% Rec: Historial(lista de strings)
% Estrategia: No aplica
plataformaHistorial([_,_,_,_,_,Historial],Historial).

% Predicado de pertenencia
% Descripción: Verifica si se cumple con la estructura y tipos válidos del TDA Plataforma.
% Dom: Plataforma(término)
% Rec: Booleano
% Estrategia: No aplica.
esPlataforma([Agentes,Cola,MaxCiclos,Seed,CicloActual,Historial]):-
    is_list(Agentes),
    is_list(Cola),
    integer(MaxCiclos),
    MaxCiclos > 0,
    integer(Seed),
    Seed > 0,
    integer(CicloActual),
    CicloActual >= 0,
    is_list(Historial).



%Funciones auxiliares

% Para RF05
% Descripción: Crea una lista de pares en formato tarea-prioridad
% Dom: Tareas(Lista)
% Rec: Pares(Lista)
% Estrategia: Recursión natural

%Caso base
paresPrioridad([],[]).

%Caso recursivo
paresPrioridad([Tarea | T], [P-Tarea | Resto]):-
    tareaPrioridad(Tarea,P),
    paresPrioridad(T,Resto).


% Descripción: Extrae una lista de tareas de una lista de pares de formato Prioridad-Tarea
% Dom: Pares(Lista)
% Rec: Tareas(Lista)
% Estrategia: Recursión natural

%Caso base
extraerTareas([],[]).

%Caso recursivo
extraerTareas([_-T | Resto], [T| Resto2 ]):-
    extraerTareas(Resto,Resto2).

% Para RF06
% Descripción: Busca un agente en la lista de agents según su identificador.
% Dom: Id(int) X Agentes(lista de agentes)
% Rec: Agente(agente)
% Estrategia: Recursión natural

buscarAgente(Id, [Agente | _],Agente):-
    agenteId(Agente,Id).

buscarAgente(Id, [_ | Resto],Agente):-
    buscarAgente(Id,Resto,Agente).


%Nota para informe: Se decidió crear la siguiente funcion auxiliar para agilizar el proceso de modificar un agente en especifico(RF06), y por si hiciese falta en otros requisitos mas adelante.

% Descripción: Reemplaza un elemento de una lista por un nuevo elemento
% Dom: Viejo(término) X Nuevo(término) X ListaVieja(lista)
% Rec: ListaNueva(lista)
% Estrategia: Recursión natural

% Caso Base
reemplazarElemento(Viejo,Nuevo,[Viejo | Resto],[Nuevo | Resto]) :- !.

% Caso recursivo
reemplazarElemento(Viejo,Nuevo,[Elemento | Resto],[Elemento | Resto2]):-
    reemplazarElemento(Viejo,Nuevo,Resto,Resto2).


% Para RF07
% Descripción: Inserta una tarea en la cola de tareas siguiendo el criterio de prioridad. La tarea queda después de las que tienen un número de prioridad menor o igual al suyo y antes de la primera con un número mayor.
% Dom: TareaNueva(tarea) X Cola(lista)
% Rec: ColaNueva(lista)
% Estrategia: Recursión natural 

% Caso Base
insertarPorPrioridad(TareaNueva,[],[TareaNueva]).

% Casos recursivos
insertarPorPrioridad(TareaNueva,[Tarea | Resto],[Tarea | Resto2]):-
    tareaPrioridad(TareaNueva,PrioridadNueva),
    tareaPrioridad(Tarea,Prioridad),
    PrioridadNueva >= Prioridad,
    insertarPorPrioridad(TareaNueva,Resto,Resto2).

insertarPorPrioridad(TareaNueva,[Tarea | Resto],[TareaNueva,Tarea | Resto]):-
    tareaPrioridad(TareaNueva,PrioridadNueva),
    tareaPrioridad(Tarea,Prioridad),
    PrioridadNueva < Prioridad.

%  Para RF08
% Descripción: Verifica que un agente tenga un rol específico y esté disponible.
% Dom: Rol(átomo de roles) X Agente(agente)
% Rec: Booleano
% Estrategia: No aplica
% Nota para el informe, predicado auxiliar pedido por el enunciado
delRol(Rol,Agente):-
    agenteRol(Agente,Rol),
    agenteEstado(Agente,disponible).

% Para RF09

% Descripción: Busca una tarea en una cola de tareas y la devuelve.
% Dom: Id(int) X Cola(lista)
% Rec: TareaBuscada(tarea)
% Estrategia: Recursión natural.

% Nota para informe en la seccion de diseño, originalmente se habia decidido diseñar un predicado para buscar y eliminar una tarea, es decir, en  un solo predicado, pero para mayor practicidad para los siguientes RF se decidió separarlos en 2.

buscarTareaEnCola(Id,[Tarea | _ ],Tarea):-
    tareaId(Tarea,Id), !.

buscarTareaEnCola(Id,[Tarea | Resto],TareaBuscada):-
    tareaId(Tarea,IdTarea),
    Id \= IdTarea,
    buscarTareaEnCola(Id,Resto,TareaBuscada).

% Descripción: Busca una tarea segun su id en una cola de tareas a partir de una plataforma.
% Dom: Plataforma(plataforma) X IdTarea(int)
% Rec: Tarea(tarea)
% Estrategia: No aplica.
buscarTarea(Plataforma,IdTarea,Tarea):-
    plataformaTareas(Plataforma,Cola),
    buscarTareaEnCola(IdTarea,Cola,Tarea).


% Descripción: Busca y elimina una tarea en la cola de tareas según su id.
% Dom: Id(int) X Cola(lista)
% Rec: ColaNueva(lista)
% Estrategia: Recursión natural.

eliminarTarea(Id,[Tarea | Resto],Resto):-
    tareaId(Tarea,Id), !.

eliminarTarea(Id,[Tarea | Resto],[Tarea | Resto2]):-
    tareaId(Tarea,IdTarea),
    Id \= IdTarea,
    eliminarTarea(Id,Resto,Resto2).

% Descripción: Crea una lista de subtareas a partir de una tarea original, asignando el resto de la complejidad a las primeras.
% Dom: Tarea(tarea) X Partes(int) X Cociente(int) X Resto(int) X Indice(int)
% Rec: ListaSubTareas(lista de tareas)
% Estrategia: Recursión natural.

% Caso base
crearSubTareas(_,Partes,_,_,Indice,[]):-
    Indice > Partes, !.

% Caso recursivo
crearSubTareas(Tarea,Partes,Cociente,Resto,Indice,[TareaNueva | Resto2]):-
    Tarea = [Id,Descripcion,Rol,Herramienta,Datos,_,Prioridad | _],
    IdNuevo is Id * 10 + Indice,
    format(string(DescripcionNueva),"~w (parte ~w de ~w)",[Descripcion,Indice,Partes]),
    
    % Se calcula la complejidad nueva
    calcularComplejidad(Indice,Resto,Cociente,ComplejidadNueva),

    % Se crea la tarea nueva
    TareaNueva = [IdNuevo,DescripcionNueva,Rol,Herramienta,Datos,ComplejidadNueva,Prioridad,pendiente,[],[]],

    IndiceNuevo is Indice + 1,
    crearSubTareas(Tarea,Partes,Cociente,Resto,IndiceNuevo,Resto2).



% Descripcion: Calcula la complejidad de una subtarea asignando el resto a las primeras
% Dom: Indice(int) X Resto(int) X Cociente(int)
% Rec: ComplejidadNueva(int)
% Estrategia: No aplica.

calcularComplejidad(Indice,Resto,Cociente,ComplejidadNueva):-
    Indice =< Resto,
    ComplejidadNueva is Cociente + 1.

calcularComplejidad(Indice,Resto,Cociente,ComplejidadNueva):-
    Indice > Resto,
    ComplejidadNueva is Cociente.

% Descripción: Encola la lista de subtareas en la plataforma utilizando el RF07: Encolar tarea.
% Dom: Plataforma(plataforma) X ListaSubTareas(lista)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión natural.

% Caso base
encolarSubTareas(Plataforma,[],Plataforma).

% Caso recursivo
encolarSubTareas(Plataforma,[Subtarea | Resto],PlataformaSalida):-
    encolarTarea(Plataforma,Subtarea,Plataforma2),
    encolarSubTareas(Plataforma2,Resto,PlataformaSalida).

%Nota para informe, este es uno de los RF que más me costó y en los que más me sirvió dividir algunos procesos en funciones auxiliares

% Para RF10
% Descripcion: Verifica si una tarea es dependiente de otra, y comprueba si su dependencia está completada.
% Dom: Datos(término) X Cola(lista)
% Rec: Booleano
% Estrategia: No aplica

% Caso 1: hay dependencia
verificarDependencia(resultado(IdDependencia),Cola):-
    buscarTareaEnCola(IdDependencia,Cola,TareaDependencia),
    tareaEstado(TareaDependencia, completada).

% Caso 2: No hay dependencia
verificarDependencia(Datos, _):-
    Datos \= resultado(_).


% Descripción: Verifica que una tarea esté pendiente y cumpla sus dependencias.
% Dom: Tarea(tarea) X Cola(lista)
% Rec: Booleano
% Estrategia: No aplica.
% Nota para informe, se optó por una funcion auxiliar para verificar las condiciones de la tarea para evitar alargar el codigo principal del RF
esTareaValida(Tarea,Cola):-
    tareaEstado(Tarea,pendiente),
    tareaDatos(Tarea,Datos),
    verificarDependencia(Datos,Cola).

% Descripción: Verifica que un agente tenga herramientas utilizables, es decir que la herramienta buscada esté entre su lista de herramientas.
% Dom: HerramientaBuscada(herramienta) X Agente(agente)
% Rec: Booleano
% Estrategia: No aplica.

tieneHerramientas(HerramientaBuscada,Agente):-
    agenteHerramientas(Agente,HerramientasAgente),
    agenteRol(Agente,RolAgente),
    elegirHerramienta(HerramientasAgente,HerramientaBuscada,RolAgente,_),!.
    


% Descripción: Se eligen los candidatos del rol exacto de la tarea si es que hay al menos uno, de lo contrario, se mantienen los genéricos. 
% Dom: Rol(átomo de roles) X CandidatosFiltrados(lista de agentes)
% Rec: GrupoCandidatos(lista de agentes)
% Estrategia: No aplica.

% Caso 1 - Hay al menos un agente con el rol exacto de la tarea
elegirGrupoCandidatos(Rol,CandidatosFiltrados,CandidatosExactos):-
    include(delRol(Rol),CandidatosFiltrados,CandidatosExactos),
    CandidatosExactos \= [], !.

% Caso 2 - No hay agentes con el rol exacto de la tarea
elegirGrupoCandidatos(_,CandidatosFiltrados,CandidatosFiltrados).

% Nota para informe(2), se creó este nuevo predicado auxiliar para corregir un error, dado que tal como estaba el RF y sus predicados auxiliares anteriores, al momento de hacer la comparacion de los agentes respecto a sus tokens e ID, se ignoraba si uno era del rol exacto o generico, pudiendo causar error de elegir uno generico por sobre uno del rol exacto.


% Descripcion: Compara dos agentes según el criterio de mayor cantidad de tokens, y menor Id.
% Dom: Agente1(agente) X Agente2(agente)
% Rec: Resultado(átomo)
% Estrategia: No aplica.

% Nota para el informe para la sección de dificultades, se me complicó entender la sintaxis del predicado de orden superior predsort/3 debido al como deben ir los argumentos, lo que significa cada uno y sobretodo como funciona el comparador

% Casos donde los tokens actuales entre los agentes son diferentes
% Caso 1: Tokens de agente 1 > Tokens de agente 2
elegirCandidato(Resultado,Agente1,Agente2):-
    agenteTokensActuales(Agente1,Tokens1),
    agenteTokensActuales(Agente2,Tokens2),
    Tokens1 > Tokens2,
    Resultado = (<) .

% Caso 2: Tokens de agente 2 > Tokens de agente 1
elegirCandidato(Resultado,Agente1,Agente2):-
    agenteTokensActuales(Agente1,Tokens1),
    agenteTokensActuales(Agente2,Tokens2),
    Tokens1 < Tokens2,
    Resultado = (>) .

% Casos donde los tokens son iguales
elegirCandidato(Resultado,Agente1,Agente2):-
    agenteTokensActuales(Agente1,Tokens1),
    agenteTokensActuales(Agente2,Tokens2),
    Tokens1 = Tokens2,
    agenteId(Agente1,Id1),
    agenteId(Agente2,Id2),
    Id1 < Id2,
    Resultado = (<) .

elegirCandidato(Resultado,Agente1,Agente2):-
    agenteTokensActuales(Agente1,Tokens1),
    agenteTokensActuales(Agente2,Tokens2),
    Tokens1 = Tokens2,
    agenteId(Agente1,Id1),
    agenteId(Agente2,Id2),
    Id2 < Id1,
    Resultado = (>) .


% Para RF11
% Descripcion: Se elige una herramienta de la lista de herramientas de un agente, distinguiendo el caso cuando el rol del agente es genérico.
% Dom: Herramientas(lista herramientas) X HerramientaBuscada(string) X Rol(átomo de roles)
% Rec: HerramientaElegida(herramienta)
% Estrategia: Backtracking.

% elegirHerramienta(Herramientas,HerramientaBuscada,Rol,HerramientaElegida)
% Caso 1 Rol generico
elegirHerramienta([HerramientaElegida | _ ],_,generico,HerramientaElegida).

% Caso 2 Rol cualquiera
elegirHerramienta(Herramientas,HerramientaBuscada,Rol,HerramientaElegida):-
    Rol \= generico,
    string_lower(HerramientaBuscada,HerramientaBuscada2),
    member(HerramientaElegida,Herramientas),
    HerramientaElegida = [NombreHerramienta | _ ],
    string_lower(NombreHerramienta,NombreHerramienta2),
    HerramientaBuscada2 == NombreHerramienta2.

% Nota para informe, se aprovechó el doble uso que tiene member

% Descripcion: Se elige la entrada dependiendo de si corresponde a los datos de una tarea o al resultado de otra tarea.
% Dom: Datos(término) X Cola(lista de tareas)
% Rec: Entrada(término)
% Estrategia: No aplica.

% Caso 1 La entrada son el resultado de otra tarea
elegirEntrada(resultado(Id),Cola,Entrada):-
    buscarTareaEnCola(Id,Cola,Tarea),
    tareaResultado(Tarea,Entrada).

% Caso 2 La entrada son los datos de la tarea
elegirEntrada(Datos,_,Datos):-
    Datos \= resultado(_).


% Descripcion: Determinar el resultado de la ejecución de una tarea según los tokens de su agente asignado y la calidad obtenida
% Dom: Plataforma(plataforma) X Tarea(tarea) X Asignado(agente) X HerramientaElegida(herramienta) X Costo(int)
% Rec: Resultado(lista con EstadoTarea,Resultado,TokensNuevos,EstadoNuevo,MemoriaNueva,EventoNuevo)
% Estrategia: No aplica.
% Caso 1 : No alcanzan los tokens
determinarResultado(Plataforma,Tarea,Asignado,_,Costo,[fallida,"sin presupuesto",TokensActuales,agotado,Memoria,EventoNuevo]):-
    Plataforma = [_,_,_,_, CicloActual,_],
    Tarea = [IdTarea | _ ],
    Asignado = [_,_,_,_,_,TokensActuales,_,_,_,_,Memoria],
    
    % Se verifica que los tokens no alcancen
    TokensActuales < Costo,

    % Evento nuevo a agregar al historial
    format(string(EventoNuevo),"ciclo ~w: tarea ~w fallida (sin presupuesto)",[CicloActual,IdTarea]).

% Caso 2 : Los tokens alcanzan pero la calidad es menor que el umbral
determinarResultado(Plataforma,Tarea,Asignado,_,Costo,[fallida,"resultado insatisfactorio",TokensNuevos,EstadoNuevo,Memoria,EventoNuevo]):-
    Plataforma = [_,_,_,Seed, CicloActual,_],
    Tarea = [IdTarea | _ ],
    Asignado = [_,_,_,_,_,TokensActuales,_,_,_,_,Memoria],
    
    % Se verifica que los tokens alcanzan pero la calidad es menor que el umbral
    TokensActuales >= Costo,
    TokensNuevos is TokensActuales - Costo,
    calidad(Seed,IdTarea,CicloActual,1,Q),
    umbralCalidad(U),
    Q < U,
    determinarEstado(TokensNuevos,EstadoNuevo),

    format(string(EventoNuevo),"ciclo ~w: tarea ~w fallida (resultado insatisfactorio)",[CicloActual,IdTarea]).

% Caso 3 : Los tokens alcanzan y la calidad alcanza o supera el umbral
determinarResultado(Plataforma,Tarea,Asignado,HerramientaElegida,Costo,[completada,Resultado,TokensNuevos,EstadoNuevo,MemoriaNueva,EventoNuevo]):-
    Plataforma = [_,ColaActual,_,Seed,CicloActual,_],
    Tarea = [IdTarea,_,_,_,DatosTarea | _ ],
    Asignado = [_,NombreAsignado,_,_,_,TokensActuales,VentanaAsignado,_,_,_,Memoria],

    % Se verifica que los tokens alcanzan y la calidad alcanza o supera el umbral
    TokensActuales >= Costo,
    TokensNuevos is TokensActuales - Costo,
    calidad(Seed,IdTarea,CicloActual,1,Q),
    umbralCalidad(Umbral),
    Q >= Umbral,

    % Se elige la entrada 
    elegirEntrada(DatosTarea,ColaActual,Entrada),
    herramientaPredicado(HerramientaElegida,Predicado),
    call(Predicado,Entrada,Resultado),

    % Se actualiza el agente y se recorta la memora
    determinarEstado(TokensNuevos,EstadoNuevo),
    recortarMemoria([IdTarea | Memoria],VentanaAsignado,MemoriaNueva),

    % Evento nuevo a agregar al historial
    format(string(EventoNuevo),"ciclo ~w: tarea ~w completada por ~w",[CicloActual,IdTarea,NombreAsignado]).



% Nota para informe, para determinar el resultado segun los tokens y la calidad, se decidió hacer un predicado auxiliar con 3 casos, además se aprovechó la estructura para facilitar la modificación del historial a diferencia de los RF anteriores.
% Nota para informe, Para evitar manejar muchos parametros de entrada en el predicado auxiliar y en la salida, se decidió que la salida fuese una lista de argumentos, entre los que se encuentran los necesarios para modificar la plataforma. Aún asi, quizá no es la forma más eficiente de realizarlo y muy posiblemente existe una mejor alternativa, lo considero como dificultad.


% Descripción: Recorta la memoria según la ventana
% Dom: Memoria(lista) X Ventana(int)
% Rec: MemoriaNueva(lista)
% Estrategia: Recursión natural.

% Caso base
recortarMemoria(_,0,[]):-
    !.

% Caso 1
recortarMemoria([],_,[]).

% Caso 2
recortarMemoria([Id | Resto],Ventana,[Id | RestoNuevo]):-
    Ventana > 0,
    VentanaNueva is Ventana - 1,
    recortarMemoria(Resto,VentanaNueva,RestoNuevo).


% Para RF12
% Descripción: Determina el resultado de una reflexion de una tarea segun si se alcanza el umbral de calidad
% Dom: Plataforma(plataforma) X Tarea(tarea) X Asignado(agente) X HerramientaElegida(herramienta) X Costo(int)
% Rec: Resultado(lista con EstadoTarea,Resultado,TokensNuevos,EstadoNuevo,MemoriaNueva,EventoNuevo)
% Estrategia: No aplica.

% Caso 1
determinarReflexion(Plataforma,Tarea,Asignado,HerramientaElegida,Costo,[completada,Resultado,TokensNuevos,EstadoNuevo,MemoriaNueva,EventoNuevo]):-
    Plataforma = [_,ColaActual,_,Seed,CicloActual,_],
    Tarea = [IdTarea,_,_,_,DatosTarea | _ ],
    Asignado = [_,NombreAsignado,_,_,_,TokensActuales,VentanaAsignado,_,_,_,Memoria],

    % Se verifica que los tokens alcanzan y la calidad alcanza o supera el umbral
    TokensActuales >= Costo,
    TokensNuevos is TokensActuales - Costo,
    calidad(Seed,IdTarea,CicloActual,2,Q),
    umbralCalidad(Umbral),
    Q >= Umbral,

    % Se elige la entrada 
    elegirEntrada(DatosTarea,ColaActual,Entrada),
    herramientaPredicado(HerramientaElegida,Predicado),
    call(Predicado,Entrada,Resultado),

    % Se actualiza el agente y se recorta la memora
    determinarEstado(TokensNuevos,EstadoNuevo),
    recortarMemoria([IdTarea | Memoria],VentanaAsignado,MemoriaNueva),

    % Evento nuevo a agregar al historial
    format(string(EventoNuevo),"ciclo ~w: tarea ~w reflexionada por ~w: completada",[CicloActual,IdTarea,NombreAsignado]).

% Caso 2
determinarReflexion(Plataforma,Tarea,Asignado,_,Costo,[fallida,"resultado insatisfactorio tras reflexionar",TokensNuevos,EstadoNuevo,Memoria,EventoNuevo]):-
    Plataforma = [_,_,_,Seed, CicloActual,_],
    Tarea = [IdTarea | _ ],
    Asignado = [_,NombreAsignado,_,_,_,TokensActuales,_,_,_,_,Memoria],
    
    % Se verifica que los tokens alcanzan pero la calidad es menor que el umbral
    TokensActuales >= Costo,
    TokensNuevos is TokensActuales - Costo,
    calidad(Seed,IdTarea,CicloActual,2,Q),
    umbralCalidad(U),
    Q < U,
    determinarEstado(TokensNuevos,EstadoNuevo),

    format(string(EventoNuevo),"ciclo ~w: tarea ~w reflexionada por ~w: fallida",[CicloActual,IdTarea,NombreAsignado]).

% Para RF13
% Descripción: Determina el estado de un agente según sus tokens restantes
% Dom: Tokens(int)
% Rec: Estado(átomo)
% Estrategia: No aplica.
determinarEstado(0,agotado).

determinarEstado(Tokens,disponible):-
    Tokens > 0.

% Para RF14
% Descripción: Se construye una lista de ids de tareas de una cola según un estado buscado.
% Dom: Cola(lista de tareas) X EstadoBuscado(átomo)
% Rec: ListaIds(lista)
% Estrategia: Recursión de Cola.

% Caso base
listaIds([],_,[]).
% Caso 2
listaIds([Tarea | Resto],EstadoBuscado,[Id | Resto2]):-
    Tarea = [Id,_,_,_,_,_,_,EstadoBuscado,_,_],
    listaIds(Resto,EstadoBuscado,Resto2).
% Caso 3
listaIds([Tarea | Resto],EstadoBuscado,Resto2):-
    Tarea = [_,_,_,_,_,_,_,EstadoActual,_,_],
    EstadoActual \= EstadoBuscado,
    listaIds(Resto,EstadoBuscado,Resto2).


% Nota para informe, se realizó este predicado auxiliar para obtener una lista con los ids de las tareas para facilitar su ejecución a traves de los predicados de recursión de cola, además se añadió una verificacion de estado




% Descripción: Realiza el proceso de asignación de una cola de tareas usando recursión de cola
% Dom: ListaIds(lista de ints) X PlataformaAcumulada(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola.
asignarColaTareas([],PlataformaSalida,PlataformaSalida).

asignarColaTareas([Tarea | Resto],PlataformaAcumulada,PlataformaSalida):-
    (asignarTarea(PlataformaAcumulada,Tarea,PlataformaMedia) -> true ; PlataformaMedia = PlataformaAcumulada),
    asignarColaTareas(Resto,PlataformaMedia,PlataformaSalida).

% Descripción: Realiza el proceso de planificación de una cola de tareas usando recursión de cola.
% Dom: ListaIds(lista de ints) X PlataformaAcumulada(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola.
planificarColaTareas([],PlataformaSalida,PlataformaSalida).

planificarColaTareas([IdTarea | Resto],PlataformaAcumulada,PlataformaSalida):-
    (PlataformaAcumulada = [_,ColaActual | _ ],
    buscarTareaEnCola(IdTarea,ColaActual,Tarea),
    tareaComplejidad(Tarea,Complejidad),
    complejidadMaxima(M),
    Complejidad > M,
    Partes is (Complejidad + M - 1) // M,
    planificarTarea(PlataformaAcumulada,IdTarea,Partes,PlataformaMedia) -> true ; PlataformaMedia = PlataformaAcumulada),
    planificarColaTareas(Resto,PlataformaMedia,PlataformaSalida).



% Descripción: Realiza el proceso de ejecución de una cola de tareas usando recursión de cola
% Dom: ListaIds(lista de ints) X PlataformaAcumulada(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola.
ejecutarColaTareas([],PlataformaSalida,PlataformaSalida).

ejecutarColaTareas([Tarea | Resto],PlataformaAcumulada,PlataformaSalida):-
    (ejecutarTarea(PlataformaAcumulada,Tarea,PlataformaMedia) -> true ; PlataformaMedia = PlataformaAcumulada),
    ejecutarColaTareas(Resto,PlataformaMedia,PlataformaSalida).

% Descripción: Realiza el proceso de reflexión de una cola de tareas usando recursión de cola
% Dom: ListaIdslista de ints) X PlataformaAcumulada(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola.
reflexionarColaTareas([],PlataformaSalida,PlataformaSalida).

reflexionarColaTareas([Tarea | Resto],PlataformaAcumulada,PlataformaSalida):-
    (reflexionarTarea(PlataformaAcumulada,Tarea,PlataformaMedia) -> true ; PlataformaMedia = PlataformaAcumulada),
    reflexionarColaTareas(Resto,PlataformaMedia,PlataformaSalida).

% Descripción: Escala cada tarea de la cola actual que siga fallida y que su agente tenga supervisor.
% Dom: ListaIds(lista de ints) X PlataformaAcumulada(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola
escalarColaTareas([],PlataformaSalida,PlataformaSalida).
escalarColaTareas([IdTarea | Resto],PlataformaAcumulada,PlataformaSalida):-
    (PlataformaAcumulada = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
        buscarTareaEnCola(IdTarea,ColaActual,Tarea),
        Tarea = [IdTarea,Descripcion,Rol,Herramienta,Datos,Complejidad,_,fallida,Agente,_],

        buscarAgente(Agente,Agentes,Asignado),
        Asignado = [_,NombreAsignado,_,_,_,_,_,_,SupervisorAsignado | _ ],
        SupervisorAsignado \= [],

        % Se escala la tarea
        eliminarTarea(IdTarea,ColaActual,ColaSinTarea),
        TareaEscalada = [IdTarea,Descripcion,Rol,Herramienta,Datos,Complejidad,1,pendiente,[],[]],
        PlataformaSinTarea = [Agentes,ColaSinTarea,MaxCiclos,Seed,CicloActual,Historial],
        encolarTarea(PlataformaSinTarea,TareaEscalada,Plataforma2),

        % Se actualiza el historial
        Plataforma2 = [Agentes2,Cola2,MaxCiclos2,Seed2,CicloActual2,Historial2],
        format(string(EventoNuevo),"ciclo ~w: tarea ~w escalada por ~w",[CicloActual,IdTarea,NombreAsignado]),
        append(Historial2,[EventoNuevo],HistorialNuevo),
        PlataformaMedia = [Agentes2,Cola2,MaxCiclos2,Seed2,CicloActual2,HistorialNuevo] -> true ; PlataformaMedia = PlataformaAcumulada),
        escalarColaTareas(Resto,PlataformaMedia,PlataformaSalida).

% Para RF16
% Descripción: Se determina el resultado según si la tarea lo guardó como [] o como cualquier otro.
% Dom: ResultadoTarea (término)
% Rec: ResultadoSalida (término)
% Estrategia: No aplica.

% Caso 1 - La tarea no tiene resultado
determinarTipoResultado([],ResultadoSalida):-
    ResultadoSalida = "sin resultado".
% Caso 2 - La tarea tiene resultado
determinarTipoResultado(ResultadoTarea,ResultadoTarea):-
    ResultadoTarea \= [].


% Para RF17

% Descripción: Calcula los tokens gastados por un agente y los suma a un acumulador
% Dom: Agente(agente) X Acumulador(int)
% Rec: AcumuladorNuevo(int)
% Estrategia: No aplica.
calcularTokensGastados(Agente,Acumulador,AcumuladorNuevo):-
    agenteTokensActuales(Agente,TokensActuales),
    agenteTokensIniciales(Agente,TokensIniciales),

    TokensGastados is TokensIniciales - TokensActuales,
    AcumuladorNuevo is Acumulador + TokensGastados.

% Descripción: Convierte la lista de eventos del historial a un string
% Dom: Historial(lista) X Acumulador(string)
% Rec: StringFinal(string)
% Estrategia: Recursión de cola
% Caso Base
historialString([],StringFinal,StringFinal).

% Caso recursivo
historialString([Evento | Resto],Acumulador,StringFinal):-
    format(string(EventoString),"~w\n",[Evento]),
    string_concat(Acumulador,EventoString,AcumuladorNuevo),
    historialString(Resto,AcumuladorNuevo,StringFinal).

% Descripción: Convierte la cola de tareas a un string.
% Dom: Tareas(lista) X Acumulador(string)
% Rec: StringFinal(string)
% Estrategia: Recursión de cola.

tareasString([],StringFinal,StringFinal).


tareasString([Tarea | Resto],Acumulador,StringFinal):-
    Tarea = [Id,Descripcion,Rol,Herramienta,Datos,Complejidad,Prioridad,Estado,Agente,Resultado],

    format(string(EventoString),"-Tarea ~w | Descripcion: ~w | Rol: ~w | Herramienta: ~w | Datos: ~w | Complejidad: ~w | Prioridad: ~w | Estado: ~w | Agente: ~w | Resultado: ~w\n",[Id,Descripcion,Rol,Herramienta,Datos,Complejidad,Prioridad,Estado,Agente,Resultado]),

    string_concat(Acumulador,EventoString,AcumuladorNuevo),
    tareasString(Resto,AcumuladorNuevo,StringFinal).

% Descripción: Convierte la lista de agentes a un string.
% Dom: Agentes(lista) X Acumulador(string)
% Rec: StringFinal(string)
% Estrategia: Recursión de cola.

agentesString([],StringFinal,StringFinal).

agentesString([Agente | Resto],Acumulador,StringFinal):-
    Agente = [Id,Nombre,Rol,_,TokensIniciales,TokensActuales,Ventana,Estado,Supervisor,Subordinados,Memoria],

    format(string(EventoString),"-Agente ~w : ~w | Rol: ~w | Estado: ~w | TokensActuales Sobre Iniciales: ~w/~w | Ventana: ~w | Supervisor: ~w | Subordinados: ~w | Memoria: ~w\n",[Id,Nombre,Rol,Estado,TokensActuales,TokensIniciales,Ventana,Supervisor,Subordinados,Memoria]),

    string_concat(Acumulador,EventoString,AcumuladorNuevo),
    agentesString(Resto,AcumuladorNuevo,StringFinal).















% Requisitos Funcionales (RF06-RF17)

% RF06 Vinculación de agentes
% Descripción: Relaciona la plataforma con otra en que el agente IdSupervisor supervisa al agente IdSubordinado. El vinculo existe en PlataformaSalida y en las plataformas que se obtienen de ella.
% Dom: Plataforma(plataforma) X IdSupervisor(int) X IdSubordinado(int)
% Rec: PlataformaSalida(plataforma)
% Estrategia: No aplica.
vincularAgentes(Plataforma,IdSupervisor,IdSubordinado,PlataformaSalida):-
    plataformaAgentes(Plataforma,Agentes),

    %Verificacion de condiciones
    buscarAgente(IdSupervisor,Agentes,Supervisor),
    buscarAgente(IdSubordinado,Agentes,Subordinado),

    agenteRol(Supervisor,RolSupervisor),
    RolSupervisor = orquestador,

    agenteRol(Subordinado,RolSubordinado),
    RolSubordinado \= orquestador,

    agenteSupervisor(Subordinado, SupervisorAsignado),
    SupervisorAsignado = [],

    %Modificacion de subordinado y supervisor
    Subordinado = [IdSub,NombreSub,RolSub,HerramientasSub,TokensInicialesSub,TokensActualesSub,VentanaSub,EstadoSub,[],SubordinadosSub,MemoriaSub],
    NuevoSubordinado = [IdSub,NombreSub,RolSub,HerramientasSub,TokensInicialesSub,TokensActualesSub,VentanaSub,EstadoSub,IdSupervisor,SubordinadosSub,MemoriaSub],

    Supervisor = [IdSup,NombreSup,RolSup,HerramientasSup,TokensInicialesSup,TokensActualesSup,VentanaSup,EstadoSup,SupervisorSup,SubordinadosSup,MemoriaSup],
    append(SubordinadosSup,[IdSubordinado],NuevoSubordinadosSup),
    NuevoSupervisor = [IdSup,NombreSup,RolSup,HerramientasSup,TokensInicialesSup,TokensActualesSup,VentanaSup,EstadoSup,SupervisorSup,NuevoSubordinadosSup,MemoriaSup],

    %Modificacion de lista de agentes
    reemplazarElemento(Subordinado,NuevoSubordinado,Agentes,AgentesNuevos),
    reemplazarElemento(Supervisor,NuevoSupervisor,AgentesNuevos,AgentesFinales),

    %Modificacion del historial
    plataformaCicloActual(Plataforma,CicloActual),
    format(string(EventoNuevo),"ciclo ~w: ~w supervisa a ~w",[CicloActual,NombreSup,NombreSub]),

    %ModificarPlataforma
    Plataforma = [_,TareasPlat,MaxCiclosPlat,SeedPlat,CicloActualPlat,HistorialPlat],
    append(HistorialPlat,[EventoNuevo],NuevoHistorialPlat),
    PlataformaSalida = [AgentesFinales,TareasPlat,MaxCiclosPlat,SeedPlat,CicloActualPlat,NuevoHistorialPlat].


% RF07 Encolado de una tarea
% Descripción: Relaciona la plataforma con otra cuya cola tiene además la tarea. La tarea queda después de las que tienen un número de prioridad menor o igual al suyo y antes de la primera con un número mayor.
% Dom: Plataforma(plataforma) X Tarea(tarea)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión natural(En insertarPorPrioidad/3).


% Nota para informe, como se comentó para la forma de encolar las tareas en el constructor de la plataforma se tenian las posibilidades de hacerlo con el uso del rf07 o con pares ordenados, en este caso se decidió hacerlo mediante pares ordenados, dado que se diseñó primero el constructor de la plataforma, aunque igualmente se diseñó el RF07, que será usado en los proximos RF.

encolarTarea(Plataforma,Tarea,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    tareaId(Tarea,Id),
    % Verificacion de que no exista una tarea con el mismo id en la cola de tareas
    \+ member([Id | _ ],ColaActual),
    
    % Se inserta la tarea en la cola de tareas y se modifica la plataforma
    insertarPorPrioridad(Tarea,ColaActual,ColaNueva),
    PlataformaSalida = [Agentes,ColaNueva,MaxCiclos,Seed,CicloActual,Historial].


% RF08 Agentes por el rol
% Descripción: Relaciona la plataforma y un rol con sus candidatos: primero los agentes disponibles del rol y después los genéricos disponibles, cada grupo en el orden la plataforma. Para el rol generico, solo los genéricos, una vez cada uno.
% Dom: Plataforma(plataforma) X Rol(átomo de roles)
% Rec: Agentes(lista de agentes)
% Estrategia: Predicados de orden superior(include/3).

% Caso rol generico
agentesPorRol(Plataforma,generico,Agentes):-
    plataformaAgentes(Plataforma,AgentesActuales),
    include(delRol(generico),AgentesActuales,Agentes).

% Caso rol especifico
agentesPorRol(Plataforma,Rol,Agentes):-
    plataformaAgentes(Plataforma,AgentesActuales),
    Rol \= generico,
    % Se filtran los agentes segun el rol especifico y los genericos
    include(delRol(Rol),AgentesActuales,AgentesRol),
    include(delRol(generico),AgentesActuales,AgentesGenericos),

    % Se unen ambas listas de agentes filtrados
    append(AgentesRol,AgentesGenericos,Agentes).


% RF09 Planificación de una tarea
% Descripción: Relaciona la plataforma con otra en que la tarea idTarea ya no está y la cola tiene Partes subtareas. 
% Dom: Plataforma(plataforma) X idTarea(int) X Partes(int)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión natural(En crearSubTareas/6 y encolarSubTareas/3).
planificarTarea(Plataforma,IdTarea,Partes,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    % Verificación de condiciones
    buscarTareaEnCola(IdTarea,ColaActual,Tarea),
    tareaEstado(Tarea,pendiente),
    Partes >= 2,
    tareaComplejidad(Tarea,Complejidad),
    Complejidad >= Partes,

    % Se elimina la tarea original de la cola
    eliminarTarea(IdTarea,ColaActual,ColaSinTarea),

    % Calculo de cociente y resto 
    Cociente is Complejidad // Partes,
    Resto is Complejidad mod Partes,

    % Creación de subtareas
    crearSubTareas(Tarea,Partes,Cociente,Resto,1,ListaSubTareas),

    % Se encolan las nuevas subtareas
    Plataforma2 = [Agentes,ColaSinTarea,MaxCiclos,Seed,CicloActual,Historial],
    encolarSubTareas(Plataforma2,ListaSubTareas,Plataforma3),

    Plataforma3 = [AgentesFinales,ColaFinal,MaxCiclosFinal,SeedFinal,CicloActualFinal,Historial2],
    format(string(EventoNuevo), "ciclo ~w: tarea ~w planificada en ~w subtareas",[CicloActualFinal,IdTarea,Partes]),
    append(Historial2,[EventoNuevo],HistorialFinal),

    PlataformaSalida = [AgentesFinales,ColaFinal,MaxCiclosFinal,SeedFinal,CicloActualFinal,HistorialFinal].



% RF10 Asignación de una tarea
% Descripción: Relaciona la plataforma con otra en que la tarea idTarea está asignada al agente que la plataforma elige con una regla fija. 
% Dom: Plataforma(plataforma) X idTarea(int)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Predicados de orden superior (include/3 y predsort/3).
asignarTarea(Plataforma,IdTarea,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    % Verificación de condiciones
    buscarTareaEnCola(IdTarea,ColaActual,Tarea),
    esTareaValida(Tarea,ColaActual),
    
    tareaHerramienta(Tarea,HerramientaRequerida),
    tareaRol(Tarea,RolRequerido),

    % Candidatos 
    agentesPorRol(Plataforma,RolRequerido,Candidatos),

    % Se filtran los candidatos 
    include(tieneHerramientas(HerramientaRequerida),Candidatos,CandidatosFiltrados),

    % Se verifica que hayan candidatos aptos
    CandidatosFiltrados \= [],

    % Se priorizan los candidatos del rol exacto sobre los genéricos
    elegirGrupoCandidatos(RolRequerido,CandidatosFiltrados,GrupoCandidatos),

    % Se elige al candidato final en base al criterio de mayor cantidad de tokens actuales y menor Id
    predsort(elegirCandidato,GrupoCandidatos,CandidatosFinales),
    CandidatosFinales = [AgenteElegido | _ ],

    % Se actualiza el agente y la tarea
    Tarea = [Id,DescripcionTarea,RolRequerido,HerramientaRequerida,DatosTarea,ComplejidadTarea,PrioridadTarea,_,_,ResultadoTarea],
    agenteId(AgenteElegido,IdAgenteElegido),
    TareaNueva = [Id,DescripcionTarea,RolRequerido,HerramientaRequerida,DatosTarea,ComplejidadTarea,PrioridadTarea,asignada,IdAgenteElegido,ResultadoTarea],
    reemplazarElemento(Tarea,TareaNueva,ColaActual,ColaNueva),

    AgenteElegido = [IdAgente,NombreAgente,RolAgente,HerramientaAgente,TokensInicialesAgente,TokensActualesAgente,VentanaAgente,_,SupervisorAgente,SubordinadosAgente,MemoriaAgente],
    AgenteNuevo = [IdAgente,NombreAgente,RolAgente,HerramientaAgente,TokensInicialesAgente,TokensActualesAgente,VentanaAgente,ocupado,SupervisorAgente,SubordinadosAgente,MemoriaAgente],
    reemplazarElemento(AgenteElegido,AgenteNuevo,Agentes,AgentesNuevos),

    % Se actualiza el historial
    format(string(NuevoEvento), "ciclo ~w: tarea ~w asignada a ~w",[CicloActual,IdTarea,NombreAgente]),
    append(Historial,[NuevoEvento],HistorialNuevo),

    PlataformaSalida = [AgentesNuevos,ColaNueva,MaxCiclos,Seed,CicloActual,HistorialNuevo].


% RF11 Ejecución de una tarea
% Descripción: Relaciona la plataforma con otra en que la tarea asignada IdTarea quedó completada o fallida
% Dom: Plataforma(plataforma) X IdTarea(int)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión natural(En recorte de memoria).

ejecutarTarea(Plataforma,IdTarea,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    % Verificación de condiciones

    % Se verifica si la tarea existe o si está asignada
    buscarTareaEnCola(IdTarea,ColaActual,Tarea),
    Tarea = [IdTarea,DescripcionTarea,RolTarea,HerramientaTarea,DatosTarea,ComplejidadTarea,PrioridadTarea,asignada,IdAsignado,_],

    buscarAgente(IdAsignado,Agentes,Asignado),
    Asignado = [IdAsignado,NombreAsignado,RolAsignado,HerramientasAsignado,TokensInicialesAsignado,_,VentanaAsignado,_,SupervisorAsignado,SubordinadosAsignado,Memoria],

    % Se elige la herramienta
    elegirHerramienta(HerramientasAsignado,HerramientaTarea,RolAsignado,HerramientaElegida),

    % Se calcula el costo
    length(Memoria,LargoMemoria),
    herramientaCosto(HerramientaElegida,CostoHerramienta),

    Costo is CostoHerramienta + ComplejidadTarea + LargoMemoria,

    determinarResultado(Plataforma,Tarea,Asignado,HerramientaElegida,Costo,Resultado),

    Resultado = [EstadoNuevoTarea,ResultadoNuevo,TokensNuevos,EstadoNuevoAgente,MemoriaNueva,EventoNuevo],

    TareaNueva = [IdTarea,DescripcionTarea,RolTarea,HerramientaTarea,DatosTarea,ComplejidadTarea,PrioridadTarea,EstadoNuevoTarea,IdAsignado,ResultadoNuevo],
    reemplazarElemento(Tarea,TareaNueva,ColaActual,ColaNueva),
    
    AsignadoNuevo = [IdAsignado,NombreAsignado,RolAsignado,HerramientasAsignado,TokensInicialesAsignado,TokensNuevos,VentanaAsignado,EstadoNuevoAgente,SupervisorAsignado,SubordinadosAsignado,MemoriaNueva],
    reemplazarElemento(Asignado,AsignadoNuevo,Agentes,AgentesNuevos),

    append(Historial,[EventoNuevo],HistorialNuevo),
    PlataformaSalida = [AgentesNuevos,ColaNueva,MaxCiclos,Seed,CicloActual,HistorialNuevo].







% RF12 Reflexión sobre una tarea
% Descripción: Relaciona la plataforma con otra en que el agente de la tarea IdTarea, fallida por calidad, la reintentó y pagó de nuevo
% Dom: Plataforma(plataforma) X IdTarea(int)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión natural(En recorte de memoria)

reflexionarTarea(Plataforma,IdTarea,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    % Verificación de condiciones

    % Se verifica si la tarea existe o si está asignada
    buscarTareaEnCola(IdTarea,ColaActual,Tarea),
    Tarea = [IdTarea,DescripcionTarea,RolTarea,HerramientaTarea,DatosTarea,ComplejidadTarea,PrioridadTarea,fallida,IdAsignado,"resultado insatisfactorio"],

    buscarAgente(IdAsignado,Agentes,Asignado),
    Asignado = [IdAsignado,NombreAsignado,RolAsignado,HerramientasAsignado,TokensInicialesAsignado,TokensActuales,VentanaAsignado,disponible,SupervisorAsignado,SubordinadosAsignado,Memoria],
    
    % Se calcula el costo
    elegirHerramienta(HerramientasAsignado,HerramientaTarea,RolAsignado,HerramientaElegida),

    length(Memoria,LargoMemoria),
    herramientaCosto(HerramientaElegida,CostoHerramienta),

    Costo is CostoHerramienta + ComplejidadTarea + LargoMemoria,

    TokensActuales >= Costo,

    
    determinarReflexion(Plataforma,Tarea,Asignado,HerramientaElegida,Costo,Resultado),

    Resultado = [EstadoNuevoTarea,ResultadoNuevo,TokensNuevos,EstadoNuevoAgente,MemoriaNueva,EventoNuevo],

    TareaNueva = [IdTarea,DescripcionTarea,RolTarea,HerramientaTarea,DatosTarea,ComplejidadTarea,PrioridadTarea,EstadoNuevoTarea,IdAsignado,ResultadoNuevo],
    reemplazarElemento(Tarea,TareaNueva,ColaActual,ColaNueva),
    
    AsignadoNuevo = [IdAsignado,NombreAsignado,RolAsignado,HerramientasAsignado,TokensInicialesAsignado,TokensNuevos,VentanaAsignado,EstadoNuevoAgente,SupervisorAsignado,SubordinadosAsignado,MemoriaNueva],
    reemplazarElemento(Asignado,AsignadoNuevo,Agentes,AgentesNuevos),

    append(Historial,[EventoNuevo],HistorialNuevo),
    PlataformaSalida = [AgentesNuevos,ColaNueva,MaxCiclos,Seed,CicloActual,HistorialNuevo].









% RF13 Delegación de una tarea
% Descripción: Relaciona la plataforma con otra en que el agente asignado a la tarea IdTarea la entregó al agente IdSubordinado, su subordinado directo.
% Dom: Plataforma(plataforma) x IdTarea(int) X IdSubordinado(int)
% Rec: PlataformaSalida(plataforma)
% Estrategia: No aplica.
delegarTarea(Plataforma,IdTarea,IdSubordinado,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    % Verificación de condiciones

    % Se verifica si la tarea existe o si está asignada
    buscarTareaEnCola(IdTarea,ColaActual,Tarea),
    tareaEstado(Tarea,asignada),
    tareaAgente(Tarea,IdAsignado),

    % Se verifica si IdSubordinado es subordinado directo del agente asignado
    buscarAgente(IdAsignado,Agentes,Asignado),
    buscarAgente(IdSubordinado,Agentes,Subordinado),

    agenteSubordinados(Asignado,ListaSubordinados),
    member(IdSubordinado,ListaSubordinados),

    % Se verifica que el que delega tenga tokens suficientes para el costo de delegacion
    agenteTokensActuales(Asignado,TokensActuales),
    costoDelegacion(Costo),
    TokensActuales >= Costo,

    % Se verifica que el subordinado esté disponible y tenga una herramienta utilizable
    agenteEstado(Subordinado,disponible),
    agenteTokensActuales(Subordinado,TokensSubordinado),
    TokensSubordinado > 0,

    tareaHerramienta(Tarea,HerramientaBuscada),
    tieneHerramientas(HerramientaBuscada,Subordinado),

    NuevosTokensActuales is TokensActuales - Costo,

    % Actualizamos la tarea, el agente asignado y el subordinado
    Tarea = [IdTarea,DescripcionTarea,RolTarea,HerramientaTarea,DatosTarea,ComplejidadTarea,PrioridadTarea,asignada,_,ResultadoTarea],
    TareaNueva = [IdTarea,DescripcionTarea,RolTarea,HerramientaTarea,DatosTarea,ComplejidadTarea,PrioridadTarea,asignada,IdSubordinado,ResultadoTarea],

    Asignado = [IdAsignado,NombreAsignado,RolAsignado,HerramientasAsignado,TokensInicialesAsignado,_,VentanaAsignado,_,SupervisorAsignado,SubordinadosAsignado,MemoriaAsignado],
    determinarEstado(NuevosTokensActuales,NuevoEstado),
    AsignadoNuevo = [IdAsignado,NombreAsignado,RolAsignado,HerramientasAsignado,TokensInicialesAsignado,NuevosTokensActuales,VentanaAsignado,NuevoEstado,SupervisorAsignado,SubordinadosAsignado,MemoriaAsignado],
    


    Subordinado = [IdSubordinado,NombreSubordinado,RolSubordinado,HerramientasSubordinado,TokensIniciales,TokensSubordinado,VentanaSubordinado,_,SupervisorSubordinado,Subordinados2,MemoriaSubordinados],  
    SubordinadoNuevo = [IdSubordinado,NombreSubordinado,RolSubordinado,HerramientasSubordinado,TokensIniciales,TokensSubordinado,VentanaSubordinado,ocupado,SupervisorSubordinado,Subordinados2,MemoriaSubordinados],
    
    reemplazarElemento(Tarea,TareaNueva,ColaActual,ColaNueva),
    reemplazarElemento(Asignado,AsignadoNuevo,Agentes,Agentes2),
    reemplazarElemento(Subordinado,SubordinadoNuevo,Agentes2,AgentesNuevos),

    % Se actualiza el historial
    format(string(NuevoEvento), "ciclo ~w: tarea ~w delegada de ~w a ~w",[CicloActual,IdTarea,NombreAsignado,NombreSubordinado]),
    append(Historial,[NuevoEvento],HistorialNuevo),

    PlataformaSalida = [AgentesNuevos,ColaNueva,MaxCiclos,Seed,CicloActual,HistorialNuevo].








% RF14: Ejecución de un ciclo
% Descripción: Relaciona la plataforma con la que resulta de un ciclo. Falla si el ciclo actual ya es igual al máximo.
% Dom: Plataforma(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola(En forma de recorrer las tareas de cada paso)
ejecutarCiclo(Plataforma,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    % Se verifican las condiciones
    CicloActual < MaxCiclos,
    NuevoCiclo is CicloActual + 1,

    Plataforma2 = [Agentes,ColaActual,MaxCiclos,Seed,NuevoCiclo,Historial],

    % Se planifican las tareas pendientes 
    listaIds(ColaActual,pendiente,IdsPlanificar),
    planificarColaTareas(IdsPlanificar,Plataforma2,Plataforma3),

    % Se asignan las tareas pendientes
    Plataforma3 = [_,Cola3 | _ ],
    listaIds(Cola3,pendiente,IdsAsignar),
    asignarColaTareas(IdsAsignar,Plataforma3,Plataforma4),

    % Se ejecutan las tareas en orden de cola
    Plataforma4 = [_,Cola4 | _ ],
    listaIds(Cola4,asignada,IdsEjecutar),
    ejecutarColaTareas(IdsEjecutar,Plataforma4,Plataforma5),

    % Se reflexionan las tareas que fallaron con "resultado insatisfactorio"
    reflexionarColaTareas(IdsEjecutar,Plataforma5,Plataforma6),

    % Se escalan las tareas del ciclo que sigan fallida y que su agente tenga supervisor
    escalarColaTareas(IdsEjecutar,Plataforma6,PlataformaSalida).






% RF15 Ejecución de la plataforma
% Descripción: Relaciona la plataforma con la que resulta de ejecutar ciclos hasta que no queden tareas pendientes ni asignadas, o hasta que el ciclo actual sea igual al máximo.
% Dom: Plataforma(plataforma)
% Rec: PlataformaSalida(plataforma)
% Estrategia: Recursión de cola.

% Caso 1 - No quedan tareas pendientes ni asignadas
ejecutarPlataforma(Plataforma,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    
    listaIds(ColaActual,pendiente,[]),
    listaIds(ColaActual,asignada,[]),

    % Se actualiza el historial
    format(string(EventoFinal),"fin: cola vacía en el ciclo ~w",[CicloActual]),
    append(Historial,[EventoFinal],HistorialNuevo),
    PlataformaSalida = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,HistorialNuevo],!.

% Caso 2 - El ciclo actual es igual al máximo
ejecutarPlataforma(Plataforma,PlataformaSalida):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,Historial],
    CicloActual >= MaxCiclos,

    % Se actualiza el historial
    EventoFinal = "fin: máximo de ciclos alcanzado",
    append(Historial,[EventoFinal],HistorialNuevo),
    PlataformaSalida = [Agentes,ColaActual,MaxCiclos,Seed,CicloActual,HistorialNuevo],!.

% Caso 3 - Ejecución de ciclos recursivo
ejecutarPlataforma(Plataforma,PlataformaSalida):-
    ejecutarCiclo(Plataforma,PlataformaMedia),
    ejecutarPlataforma(PlataformaMedia,PlataformaSalida).   


% Nota para informe, se aprovechó el predicado auxiliar listaIds hecho para el RF14, para verificar mediante recursión de cola que no queden tareas pendientes ni asignadas.

% RF16 Consulta de tareas
% Descripción: Relaciona cada tarea de la cola con su id, estado y resultado.
% Dom: Plataforma(plataforma) X IdTarea(int,ligado o sin ligar)
% Rec: Estado(átomo de estadosTarea) X Resultado(término)
% Estrategia: Backtracking sin predicados de orden superior.
consultarTarea(Plataforma,IdTarea,Estado,ResultadoSalida):-
    plataformaTareas(Plataforma,Cola),
    member(Tarea,Cola),
    Tarea = [IdTarea,_,_,_,_,_,_,Estado,_,Resultado],
    determinarTipoResultado(Resultado,ResultadoSalida).




% RF17 Representación como string
% Descripción: Relaciona la plataforma con un string de varias líneas que la muestra.
% Dom: Plataforma(plataforma)
% Rec: String(string)
% Estrategia: Predicados de orden superior y recursión de cola.
imprimirPlataforma(Plataforma,StringFinal):-
    Plataforma = [Agentes,ColaActual,MaxCiclos,_,CicloActual,Historial],
    

    % Se calcula el total de tokens gastados
    foldl(calcularTokensGastados,Agentes,0,TotalTokensGastados),

    agentesString(Agentes,"",AgentesString),
    tareasString(ColaActual,"",TareasString),
    historialString(Historial,"",HistorialString),

    % Plataforma
    format(string(StringFinal),"\n PLATAFORMA \n Ciclo: ~w / ~w\n Tokens gastados: ~w\n AGENTES\n~w TAREAS\n~w HISTORIAL\n~w",[CicloActual,MaxCiclos,TotalTokensGastados,AgentesString,TareasString,HistorialString]).

