function [ U_node, pertes, I_branches ] = PF_radial(mat_Z, mat_BR, mat_C, N_nodes, P_bus, branches2, U_NB  )
% Calcul de power-Flow backward-forward
% inputs:
%   - matrices mat_Z, mat_BR, mat_C (voir fonction matrices_PF_radial pour
%   definition)
%   - P_bus : puissances injectees/soutirees aux noeuds (noeuds PQ)
%   - N_nodes : nombre de noeuds
%   - U_NB : tension du noeud bilan
% outputs:
%   - U_node : modules et phase des tensions en chaque noeud
%   - pertes : pertes actives
%   - I_branches : courants de branches (impedance RX)

%% initialisation
j_elec = sqrt(-1);
omega=100*pi;

V_node_F = U_NB *ones(N_nodes-1,1)/sqrt(3);
V_node_B = V_node_F*0; % initialisation
mat_Z = mat_Z(2:end,2:end);
mat_BR = mat_BR(2:end,2:end);
mat_C = mat_C(2:end);
boucle=0;
P_bus = sortrows(P_bus,1); %pour classer les n° de noeud dans l'ordre croissant
while max(abs(V_node_F - V_node_B)./V_node_F)>1e-3
    boucle = boucle + 1;
    V_node_B = V_node_F;
    I_load = (P_bus(2:end,2) - j_elec*P_bus(2:end,3))/3./conj(V_node_F);
    I_node = I_load +  j_elec*omega*mat_C.*V_node_F;
    V_node_F = U_NB/sqrt(3) - mat_Z*mat_BR*I_node;
end
I_branches = zeros(N_nodes-1,3); % n°, courant, Imax
I_branches(:,1) = (2:N_nodes)';
I_branches(:,2) = abs(mat_BR*I_node);
aa = sortrows(branches2,3);
I_branches(:,3) = aa(:,7);

pertes = 3*sum(real(diag(mat_Z).*I_branches(:,2).*conj(I_branches(:,2)))*1e-6);


U_node = ones(N_nodes,3)*U_NB;
U_node(2:end,2) = abs(V_node_F)*sqrt(3);
U_node(2:end,3) = angle(V_node_F)*180/pi;
U_node(1,3) = 0;
U_node(:,1) = (1:N_nodes)';

%return  
U_node(:,2) = U_node(:,2)*1e-3;


end

