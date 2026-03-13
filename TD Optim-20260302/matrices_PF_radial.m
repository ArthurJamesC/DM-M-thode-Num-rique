function [ mat_Z, mat_BR, mat_C, N_nodes, branches2 ] = matrices_PF_radial( branches, node_NB  )
%UNTITLED2 Summary of this function goes here
%   Detailed explanation goes here
% branches : branches data (N1 N2 R X C)
% P_bus : P,Q nodes data (N P Q)
% node_NB : number of the slack node (source)

omega=100*pi;
j_elec = sqrt(-1);

%% Ordre des noeuds
liste_nodes = unique(branches(:,1:2));
N_nodes = numel(liste_nodes);
ordre_nodes = zeros(numel(liste_nodes),3);
ordre_nodes(:,1) = liste_nodes;
for pp = 1:numel (liste_nodes)
    if abs(liste_nodes(pp) - node_NB)>0     % ce n'est pas le NB
        ordre_nodes(pp,2) = numel(find(branches(:,(1:2))==liste_nodes(pp)));
    end
end

%% Resolution Backward-Forward en courant
% methode de la these Emmanuelle Vanet
% initialisation : 
%   - determination de la matrice qui donne le courant de chaque branche en fonction des courants des charges/prod
%   connectes sur les noeuds en aval de la branche. La methode convient si les elements raccordes sont des  noeuds P,Q
%   - determination de la matrice des impedances R,X des branches qui font
%   le lien entre chaque noeud et le noeud de référence (noeud HTB)
%   - determination de la matrice des capacites sur chaque noeud
%   - calcul des courants injectes/soutires aux noeuds = somme ds courants
%   de charge/prod et capacitifs

% Etape n°1 : determination des numeros de branches

ordre_nodes = [ordre_nodes(:,1:2) ordre_nodes(:,2)] ; % Node ordre ordre_courant
branches2 = [branches(:,1:2) zeros(numel(branches(:,1)),1) branches(:,3:6)];    % Nup Ndown branch_number R X C Imax
% branches2 (:,3) = branches2(:,2);     % sera determine par le classement des noeuds N1 et N2
    
while sum(ordre_nodes(:,3))>0
    liste_nodes_ordre_1  = find(ordre_nodes(:,3)==1);  % liste noeud ordre 1, position dans ordre_nodes
    for pp = liste_nodes_ordre_1'
        N2 = ordre_nodes(pp,1);         % noeud aval
        BR = find(branches2(:,2)==N2);  % troncon analyse dans la liste des branches
        if numel(BR) > 0
            N1 = branches2(BR,1);       % noeud amont de la branche        
        else
            BR = find(branches2(:,1)==N2 & branches2(:,3)==0);
            N1 = branches2(BR,2);       % noeud amont de la branche
            branches2(BR,1) = N1;       % on met le noeud amont en colonne 1
            branches2(BR,2) = N2;
        end
        branches2 (BR,3) = N2;
        ordre_nodes(pp,3) = ordre_nodes(pp,3)-1; % decrementation de l'ordre du noeud aval
        N_up = find(ordre_nodes(:,1)==N1);
        ordre_nodes(N_up,3) = ordre_nodes(N_up,3)-1; % decrementation de l'ordre du noeud amont       
    end
end

% Etape n°2 : 
%   -determination de la matrice [mat_Z] des impedances series entre
%       chaque noeud et le noeud bilan
%   - determination de la matrice [mat_BR] qui porecise les noeuds en aval
%   d'une branche
% on rempli les matrices en parcourant tous les noeuds N2 (colonne 2) de la matrice branches2
mat_Z1 = zeros(N_nodes,N_nodes); % pour que chaque noeud (col) donne les n° 
                                % de branches pour remonter au noeud bilan
mat_Z = zeros(N_nodes,N_nodes); % pour que chaque noeud (col) donne les impedances 
                                % R+jX des branches pour remonter au noeud bilan
mat_BR = zeros(N_nodes,N_nodes); % pour calculer les courants de branches 
                            % en fonction des coursnats des noeuds en aval
liste_branches = zeros(N_nodes-1,N_nodes-1);
for pp = 1:numel(branches2(:,1))
    %liste_branches = zeros(1,N_nodes);
    N_dn0 = branches2(pp,2);    % noeud de depart pour remonter vers le noeud bilan
    N_up = branches2(pp,1);
    N_dn = N_dn0;
    mat_Z1(N_dn,N_dn) = 1;
    mat_Z(N_dn,N_dn) = branches2(pp,4) + j_elec*branches2(pp,5);
    mat_BR(N_dn,N_dn) = 1;
    rg = 1;    
    while abs(N_up - node_NB) > 0
        mat_BR(N_up,N_dn0) = 1;
        mat_Z1(N_dn0,N_up) = 1;
        liste_branches(pp,rg) = N_dn;
        N_dn = N_up;
        pos = find(branches2(:,2)==N_dn);
        mat_Z(N_dn0,N_dn) = branches2(pos,4) + j_elec*branches2(pos,5);
        N_up = branches2(pos,1);
        rg = rg+1;        
    end
%     mat_BR(N_dn,N_dn) = 1;
%     mat_Z(N_dn,N_dn) = 1;
    liste_branches(pp,rg) = N_dn;   % ajout de la branche de connexion au noeud bilan
end

% Etape n°3 : 
%   - on calcule la  matrice des capacites affectees sur chaque noeud
mat_C = zeros(N_nodes,1);   
for pp = 1:numel(branches2(:,1))
    node = branches2(pp,2);     % noeud aval de la branche consideree
    mat_C(node) = branches2(pp,6)/2;
    for kk = 1:numel(branches2(:,1))    % on cherche les branches connectees à ce noeud aval
        if branches2(kk,1) == node
            mat_C(node) = mat_C(node) + branches2(kk,6)/2;
        end
    end
end

end

