:- module(herramienta_24422208_HaroMedina, [
    herramienta/5, herramientaNombre/2, herramientaRol/2,
    herramientaCosto/2, herramientaPredicado/2,esHerramienta/1
    ]).


%TDA Herramienta
% Descripción: Construye una herramienta relacionando un nombre, un rol, un costo y el nombre de un predicado.
% Dom: Nombre(string) X Rol(átomo de roles) X Costo(int mayor que 0) X Predicado(átomo,nombre de un predicado de aridad 2)
% Rec: Herramienta (herramienta)
% Estrategia: No aplica


herramienta(Nombre,Rol,Costo,Predicado,Herramienta):-
    Herramienta = [Nombre,Rol,Costo,Predicado],
    
    %Validacion de los parametros
    esHerramienta(Herramienta).

% SELECTORES

% Descripción: Relaciona una herramienta con su nombre.
% Dom: Herramienta(herramienta)
% Rec: Nombre(string)
% Estrategia: No aplica
herramientaNombre([Nombre, _, _, _], Nombre).


% Descripción: Relaciona una herramienta con el rol al que pertenece.
% Dom: Herramienta(herramienta)
% Rec: Rol(átomo de roles)
% Estrategia: No aplica
herramientaRol([_, Rol, _, _],Rol).

% Descripción: Relaciona una herramienta con su costo.
% Dom: Herramienta(herramienta)
% Rec: Costo(int mayor que 0)
% Estrategia: No aplica
herramientaCosto([_, _, Costo, _], Costo).

% Descripción: Relaciona una herramienta con el nombre de su predicado.
% Dom: Herramienta(herramienta)
% Rec: Predicado(átomo,nombre de un predicado de aridad 2)
% Estrategia: No aplica
herramientaPredicado([_, _, _, Predicado], Predicado).

% Predicado de Pertenencia
% Descripción: Verifica si se cumple con la estructura y tipos válidos del TDA Herramienta.
% Dom: Herramienta(término)
% Rec: Booleano
% Estrategia: No aplica.
esHerramienta([Nombre,Rol,Costo,Predicado]):-
    string(Nombre),
    Nombre \= "",
    atom(Rol),
    integer(Costo),
    Costo > 0,
    atom(Predicado).

