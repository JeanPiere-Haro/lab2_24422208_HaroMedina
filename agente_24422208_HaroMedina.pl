:- module(agente_24422208_HaroMedina, [
    agente/7, agenteId/2,agenteNombre/2,agenteRol/2,agenteHerramientas/2,agenteTokensIniciales/2,
    agenteTokensActuales/2,agenteVentana/2,agenteEstado/2,agenteSupervisor/2,agenteSubordinados/2,
    agenteMemoria/2,esAgente/1
    ]).

:-use_module(herramienta_24422208_HaroMedina).


%TDA Agente
% Descripción: Construye un agente relacionando sus datos.
% Dom: Id(int mayor que 0) X Nombre(string) X Rol(átomo de roles) X Herramientas(lista de herramientas) X Tokens(int mayor o igual que 0) X Ventana(int mayor que 0)
% Rec: Agente(agente)
% Estrategia: No aplica

%Caso estado agotado
agente(Id,Nombre,Rol,Herramientas,0,Ventana,Agente):-
    Agente = [Id,Nombre,Rol,Herramienas,0,0,Ventana,agotado,[],[],[]],
    % Validación de parámetros
    esAgente(Agente).


%Caso estado disponible
agente(Id,Nombre,Rol,Herramientas,Tokens,Ventana,Agente):-
    Tokens > 0,
    Agente = [Id,Nombre,Rol,Herramientas,Tokens,Tokens,Ventana,disponible,[],[],[]],
    esAgente(Agente).


%SELECTORES 

% Descripción: Relaciona con un agente con su ID.
% Dom: Agente(agente)
% Rec: Id(int)
% Estrategia: No aplica
agenteId([Id | _ ],Id).


% Descripción: Relaciona con un agente con su nombre.
% Dom: Agente(agente)
% Rec: Nombre(string)
% Estrategia: No aplica
agenteNombre([_,Nombre | _ ],Nombre).


% Descripción: Relaciona con un agente con su rol.
% Dom: Agente(agente)
% Rec: Rol(átomo de roles)
% Estrategia: No aplica
agenteRol([_,_,Rol | _ ],Rol).

% Descripción: Relaciona con un agente con su lista de herramientas.
% Dom: Agente(agente)
% Rec: Herramientas(lista de herramientas)
% Estrategia: No aplica
agenteHerramientas([_,_,_,Herramientas | _],Herramientas).


% Descripción: Relaciona con un agente con sus tokens iniciales.
% Dom: Agente(agente)
% Rec: TokensIniciales(int)
% Estrategia: No aplica
agenteTokensIniciales([_,_,_,_,TokensIniciales | _ ],TokensIniciales).

% Descripción: Relaciona con un agente con sus tokens actuales.
% Dom: Agente(agente)
% Rec: TokensActuales(int)
% Estrategia: No aplica
agenteTokensActuales([_,_,_,_,_,TokensActuales | _ ],TokensActuales).

% Descripción: Relaciona con un agente con su ventana.
% Dom: Agente(agente)
% Rec: Ventana(int)
% Estrategia: No aplica
agenteVentana([_,_,_,_,_,_,Ventana | _ ],Ventana).

% Descripción: Relaciona con un agente con su estado actual.
% Dom: Agente(agente)
% Rec: Estado(átomo)
% Estrategia: No aplica
agenteEstado([_,_,_,_,_,_,_,Estado | _ ],Estado).

% Descripción: Relaciona con un agente con el ID de su supervisor
% Dom: Agente(agente)
% Rec: Supervisor(int)
% Estrategia: No aplica
agenteSupervisor([_,_,_,_,_,_,_,_,Supervisor | _ ],Supervisor).

% Descripción: Relaciona con un agente con la lista de ID's de sus agentes subordinados
% Dom: Agente(agente)
% Rec: Subordinados(lista)
% Estrategia: No aplica
agenteSubordinados([_,_,_,_,_,_,_,_,_,Subordinados | _],Subordinados).

% Descripción: Relaciona con un agente con su memoria.
% Dom: Agente(agente)
% Rec: Memoria(lista)
% Estrategia: No aplica
agenteMemoria([_,_,_,_,_,_,_,_,_,_,Memoria],Memoria).

% Predicado de pertenencia
% Descripción: Verifica si se cumple con la estructura y tipos válidos del TDA Agente.
% Dom: Agente(término)
% Rec: Booleano
% Estrategia: No aplica.
esAgente([Id,Nombre,Rol,Herramientas,TokensIniciales,TokensActuales,Ventana,Estado,_,Subordinados,Memoria]):-
    integer(Id),
    Id > 0,
    string(Nombre),
    atom(Rol),
    is_list(Herramientas),
    integer(TokensIniciales),
    TokensIniciales >= 0,
    integer(TokensActuales),
    TokensActuales >= 0,
    integer(Ventana),
    Ventana > 0,
    atom(Estado),
    is_list(Subordinados),
    is_list(Memoria).