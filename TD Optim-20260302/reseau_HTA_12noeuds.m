function [ P_bus, branches, U_NB, node_NB, U_HTA ] = reseau_HTA_12noeuds
%UNTITLED5 Summary of this function goes here
%   Detailed explanation goes here

%% Donnees
U_HTB = 66e3;
U_HTA = 20e3;
Pcc_HTB = 600e10;
S_Xfo = 36e6;
m_Xfo = 20/63;
ucc_Xfo = 0.15;
omega=100*pi;
j_elec = sqrt(-1);

node_NB = 1;    % numero du noeud bilan (reseau HTB)
node_HTA = 2;    % numero du noeud du jeu de barres HTA

U_NB = U_HTB*m_Xfo;  % tension au noeud bilan

I_Xfo_HTA = S_Xfo/sqrt(3)/U_HTA;

R = 0.25;    % ohm/km
C_cab = 0.3e-6;    % F/km      ligne cablee
X_cab = 0.1;        % ohm/km    ligne cablee
C_oh = 5e-9;        % F/km      ligne OHL
X_oh = 0.35;        % ohm/km    ligne OHL

L_23 = 10;
L_24 = 10;
L_25 = 5;
L_56 = 5;
L_57 = 3;
L_68 = 4;
L_69 = 2;
L_810 = 2;
L_811 = 3;
L_912 = 3;

P_2 = 15e6;     % puissance charge en W
P_3 = 5e6;
P_4 = -6e6;
P_5 = -5e6;
P_6 = 3e6;
P_7 = 2e6;
P_8 = 1e6;
P_9 = 1e6;
P_10 = 1e6;
P_11 = 0.5e6;
P_12 = 0.5e6;

tan_phi = 0.3; 

%% Definition des charges pour chaque noeud
% P_bus : N°bus    P   Q
P_bus = [
    1   0       0
    2   P_2     P_2*tan_phi
    3   P_3     P_3*tan_phi
    4   P_4     0
    5   P_5     0
    6   P_6     P_6*tan_phi
    7   P_7     P_7*tan_phi
    8   P_8     P_8*tan_phi
    9   P_9     P_9*tan_phi
    10  P_10    P_10*tan_phi
    11  P_11    P_11*tan_phi
    12  P_12    P_12*tan_phi
    ];

%% definition de la topologie du reseau
X_12 = U_HTA^2*(1/Pcc_HTB + ucc_Xfo/S_Xfo);

% branches : N1 N2  R   X   C    Imax
branches = [
    1   2   0   X_12    0   I_Xfo_HTA   
    2   3   R*L_23      X_oh*L_23       C_oh*L_23       300
    2   4   R*L_24      X_cab*L_24      C_cab*L_24      300
    2   5   R*L_25      X_cab*L_25      C_cab*L_25      300
    5   6   R*L_56      X_oh*L_56       C_oh*L_56       200
    5   7   R*L_57      X_oh*L_57       C_oh*L_57       200
    6   8   R*L_68      X_oh*L_68       C_oh*L_68       200
    6   9   R*L_69      X_oh*L_69       C_oh*L_69       200
    8   10  R*L_810     X_oh*L_810      C_oh*L_810      150
    8   11  R*L_811     X_oh*L_811      C_oh*L_811      150
    9   12  R*L_912     X_oh*L_912      C_oh*L_912      150
    ];
% 
end

