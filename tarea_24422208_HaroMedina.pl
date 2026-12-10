:- module(tarea_24422208_HaroMedina, [
    tarea/8, tareaId/2, tareaDescripcion/2, tareaRol/2,
    tareaHerramienta/2, tareaDatos/2, tareaComplejidad/2,
    tareaPrioridad/2, tareaEstado/2, tareaAgente/2,tareaResultado/2,esTarea/1
    ]).


%TDA Tarea
% Descripción: Construye una tarea relacionando sus datos, donde la tarea nace pendiente, sin agente y sin resultado.
% Dom: Id(int mayor que 0) X Descripcion(string) X Rol(átomo de roles) X Herramienta(string) X Datos(término) X Complejidad(int mayor que 0) X Prioridad(int entre 1 y 5)
% Rec: Tarea(tarea)
% Estrategia: No aplica
tarea(Id,Descripcion,Rol,Herramienta,Datos,Complejidad,Prioridad,Tarea):-
    Tarea = [Id,Descripcion,Rol,Herramienta,Datos,Complejidad,Prioridad,pendiente,[],[]],
    esTarea(Tarea).


%SELECTORES

% Descripción: Relaciona una tarea con su ID.
% Dom: Tarea(tarea)
% Rec: Id(int mayor que 0)
% Estrategia: No aplica
tareaId([Id | _], Id).

% Descripción: Relaciona una tarea con su descripción.
% Dom: Tarea(tarea)
% Rec: Descripcion(string)
% Estrategia: No aplica
tareaDescripcion([_ , Descripcion | _ ],Descripcion).


% Descripción: Relaciona una tarea con su rol requerido.
% Dom: Tarea(tarea)
% Rec: Rol(átomo de roles)
% Estrategia: No aplica
tareaRol([_,_,Rol | _ ],Rol).


% Descripción: Relaciona una tarea con el nombre de la herramienta requerida.
% Dom: Tarea(tarea)
% Rec: Herramienta(string)
% Estrategia: No aplica
tareaHerramienta([_,_,_,Herramienta | _],Herramienta).

% Descripción: Relaciona una tarea con sus datos de entrada o dependencia.
% Dom: Tarea(tarea)
% Rec: Datos(término)
% Estrategia: No aplica
tareaDatos([_,_,_,_,Datos | _ ],Datos).

% Descripción: Relaciona una tarea con su complejidad.
% Dom: Tarea(tarea)
% Rec: Complejidad(int mayor que 0)
% Estrategia: No aplica
tareaComplejidad([_,_,_,_,_,Complejidad | _ ],Complejidad).

% Descripción: Relaciona una tarea con su nivel de prioridad.
% Dom: Tarea(tarea)
% Rec: Prioridad(int entre 1 y 5)
% Estrategia: No aplica
tareaPrioridad([_,_,_,_,_,_,Prioridad | _],Prioridad).

% Descripción: Relaciona una tarea con su estado actual.
% Dom: Tarea(tarea)
% Rec: Estado(átomo)
% Estrategia: No aplica
tareaEstado([_,_,_,_,_,_,_,Estado | _],Estado).

% Descripción: Relaciona una tarea con el ID de su agente asignado.
% Dom: Tarea(tarea)
% Rec: Agente(int)
% Estrategia: No aplica
tareaAgente([_,_,_,_,_,_,_,_,Agente | _],Agente).

% Descripción: Relaciona una tarea con su resultado obtenido.
% Dom: Tarea(tarea)
% Rec: Resultado(término)
% Estrategia: No aplica
tareaResultado([_,_,_,_,_,_,_,_,_,Resultado],Resultado).

% Predicado de pertenencia
% Descripción: Verifica si se cumple con la estructura y tipos válidos del TDA Tarea.
% Dom: Tarea(término)
% Rec: Booleano
% Estrategia: No aplica.
esTarea([Id,Descripcion,Rol,Herramienta,_,Complejidad,Prioridad,Estado,_,_]):-
    integer(Id),
    Id > 0,
    string(Descripcion),
    atom(Rol),
    string(Herramienta),
    integer(Complejidad),
    Complejidad > 0,
    integer(Prioridad),
    Prioridad >= 1,
    Prioridad =< 5,
    atom(Estado).