import numpy as np

def reseau_HTA_12noeuds():
    # Données
    U_HTB = 66e3
    U_HTA = 20e3
    Pcc_HTB = 600e10
    S_Xfo = 36e6
    m_Xfo = 20/63
    ucc_Xfo = 0.15
    omega = 100 * np.pi
    j_elec = 1j
    
    node_NB = 1  # Numéro du noeud bilan (réseau HTB)
    node_HTA = 2  # Numéro du noeud du jeu de barres HTA
    
    U_NB = U_HTB * m_Xfo  # Tension au noeud bilan
    
    I_Xfo_HTA = S_Xfo / np.sqrt(3) / U_HTA
    
    R = 0.25  # ohm/km
    C_cab = 0.3e-6  # F/km ligne câblée
    X_cab = 0.1  # ohm/km ligne câblée
    C_oh = 5e-9  # F/km ligne OHL
    X_oh = 0.35  # ohm/km ligne OHL
    
    # Longueurs des lignes (km)
    lengths = {
        (2, 3): 10, (2, 4): 10, (2, 5): 5, (5, 6): 5, (5, 7): 3,
        (6, 8): 4, (6, 9): 2, (8, 10): 2, (8, 11): 3, (9, 12): 3
    }
    
    # Puissances des charges (W)
    P_bus_values = {
        2: 15e6, 3: 5e6, 4: -6e6, 5: -5e6, 6: 3e6,
        7: 2e6, 8: 1e6, 9: 1e6, 10: 1e6, 11: 0.5e6, 12: 0.5e6
    }
    
    tan_phi = 0.3
    
    # Définition des charges pour chaque noeud
    P_bus = np.array([
        [1, 0, 0]
    ] + [[bus, P, P * tan_phi] for bus, P in P_bus_values.items()])
    
    P_bus[3][2]=0
    P_bus[4][2]=0
    
    # Définition de la topologie du réseau
    X_12 = U_HTA**2 * (1/Pcc_HTB + ucc_Xfo/S_Xfo)
    
    branches = [
        [1, 2, 0, X_12, 0, I_Xfo_HTA]
    ]
    
    for (N1, N2), L in lengths.items():
        X = X_oh * L if (N1, N2) in [(2, 3), (5, 6), (5, 7), (6, 8), (6, 9), (8, 10), (8, 11), (9, 12)] else X_cab * L
        C = C_oh * L if (N1, N2) in [(2, 3), (5, 6), (5, 7), (6, 8), (6, 9), (8, 10), (8, 11), (9, 12)] else C_cab * L
        Imax = 300 if N1 == 2 else 200 if N1 == 5 or N1 == 6 else 150
        branches.append([N1, N2, R * L, X, C, Imax])
    
    branches = np.array(branches)
    return P_bus, branches, U_NB, node_NB, U_HTA


