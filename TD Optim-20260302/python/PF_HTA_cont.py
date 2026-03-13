import numpy as np
from reseau_HTA_12noeuds import reseau_HTA_12noeuds
from matrices_PF_radial import matrices_PF_radial
from PF_radial import PF_radial
import pandas as pd


def PF_HTA_cont(P_bat):
    """
    Fonction convertie de PF_HTA1 en Python.

    Paramètres
    ----------
    P_bat : array-like
        Injection de puissance(s) (par exemple, sous forme de liste ou tableau NumPy).

    Renvoie
    -------
    pertes : float ou ndarray
        La perte calculée.
    C_NL : ndarray
        Tableau des contraintes non linéaires.
    Ceq_NL : ndarray
        Tableau vide (aucune contrainte d'égalité).

    Remarque
    --------
    Cette fonction nécessite l'implémentation des fonctions suivantes :
        - reseau_hta_12noeuds()
        - matrices_pf_radial(branches, node_NB)
        - pf_radial(mat_Z, mat_BR, mat_C, N_nodes, P_bus, branches2, U_NB)
    """

    # Choix du réseau HTA (pour 12 nœuds)
    # Doit renvoyer : P_bus, branches, U_NB, node_NB, U_HTA
    P_bus, branches, U_NB, node_NB, U_HTA = reseau_HTA_12noeuds()

    # Injection de la batterie au nœud 8 (attention aux indices : Python commence à 0)
    # MATLAB : P_bus(8,2) = P_bus(8,2) + P_bat(1)
    P_bus[7, 1] = P_bus[7, 1] + P_bat

    # Calcul des matrices du réseau radial pour le Power Flow
    # Renvoie : mat_Z, mat_BR, mat_C, N_nodes, branches2
    N_nodes, mat_Z, mat_BR, mat_C = matrices_PF_radial(branches, node_NB)

    # Calcul du Power Flow (méthode backward-forward)
    # Renvoie : U_nodekV, pertes, I_branches
    U_nodekV, pertes, I_branches = PF_radial(
        mat_Z, mat_BR, mat_C, N_nodes, P_bus, branches, U_NB
    )

    # Conversion de U_HTA de V en kV
    U_HTA = U_HTA * 1e-3  # passage de V en kV
    Umax = U_HTA * 1.05
    Umin = U_HTA * 0.95

    # Calcul des contraintes non linéaires
    # MATLAB : U_nodekV(2:end,2) correspond à U_nodekV[1:, 1] en Python (rappel : indices à partir de 0)
    part1 = U_nodekV[1:, 1] - Umax
    part2 = -U_nodekV[1:, 1] + Umin
    part3 = I_branches[:, 1] - I_branches[:, 2]
    C_NL = np.concatenate([part1, part2, part3])

    # Aucune contrainte d'égalité
    Ceq_NL = np.array([])

    lignes_filtrees = U_nodekV[(U_nodekV[:, 1] < Umin) | (U_nodekV[:, 1] > Umax)]
    df = pd.DataFrame(lignes_filtrees, columns=["Noeud", "Tension", "Phase"])
    print(df.to_string(index=False))

    lignes_filtrees = I_branches[I_branches[:, 1] > I_branches[:, 2]]
    df = pd.DataFrame(lignes_filtrees, columns=["Branche", "Courant", "Courant Max"])
    print(df.to_string(index=False))
    return
