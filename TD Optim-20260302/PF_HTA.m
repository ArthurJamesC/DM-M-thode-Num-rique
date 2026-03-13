function [ pertes, C_NL, Ceq_NL ] = PF_HTA( P_bat )
% function [pertes, C_NL, Ceq_NL] = computeall(P_bat)
%UNTITLED10 Summary of this function goes here
%   Detailed explanation goes here
% pertes : fonction a minimiser
% C_NL : contraintes NL a satisfaire (tensions et courants des branches)
 P_bat = P_bat'; % pour algo GA
%% choix du reseau HTA
%[ P_bus, branches, U_NB, node_NB, U_HTA ] = reseau_HTA_7noeuds;
[ P_bus, branches, U_NB, node_NB, U_HTA ] = reseau_HTA_12noeuds;
%P_bat = -1e6*0.6; %Qbat = 0
% une batterie au noeud 8
% P_bus(8,2) = P_bus(8,2) + P_bat(1);
% une seconde batterie au noeud 9
% P_bus(9,2) = P_bus(9,2) + P_bat(2);
% une batterie sur chaque noeud
 P_bus(2:end,2) = P_bus(2:end,2) + P_bat;

%% calcul des matrices du reseau radial pour le Power Flow
[ mat_Z, mat_BR, mat_C, N_nodes, branches2 ] = matrices_PF_radial( branches, node_NB  );

%% Calcul de power-Flow backward-forward
[ U_nodekV, pertes, I_branches ] = PF_radial(mat_Z, mat_BR, mat_C, N_nodes, P_bus, branches2, U_NB);

% contraintes NL
U_HTA = U_HTA*1e-3;     % passage V -> kV
Umax = U_HTA*1.05;
Umin = U_HTA*0.95;

% C_NL = [U_nodekV(2:end,2)-Umax ; -U_nodekV(2:end,2) + Umin ; I_branches(:,2)-I_branches(:,3); -I_branches(:,2)];
C_NL = [U_nodekV(2:end,2)-Umax ; -U_nodekV(2:end,2) + Umin ; I_branches(:,2)-I_branches(:,3)];
Ceq_NL = [];

% if C_NL <=0
%     I9branches
%     pertes
% end


end

