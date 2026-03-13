import numpy as np

def PF_radial(mat_Z, mat_BR, mat_C, N_nodes, P_bus, branches, U_NB):
    """
    Calcul de power-Flow backward-forward
    inputs:
        - matrices mat_Z, mat_BR, mat_C (voir fonction matrices_PF_radial pour definition)
        - P_bus : puissances injectees/soutirees aux noeuds (noeuds PQ)
        - N_nodes : nombre de noeuds
        - U_NB : tension du noeud bilan
    outputs:
        - U_node : modules et phase des tensions en chaque noeud
        - pertes : pertes actives
        - I_branches : courants de branches (impedance RX)
    """
    
    # Initialisation
    j_elec = 1j  # sqrt(-1) in Python
    omega = 100 * np.pi

    V_node_F = U_NB * np.ones((N_nodes-1,1), dtype=complex) / np.sqrt(3)
    V_node_B = np.zeros_like(V_node_F, dtype=complex)

    # Sort P_bus by the first column (node numbers)
    P_bus = P_bus[np.argsort(P_bus[:, 0])]

    # Backward-forward power flow iteration
    while np.max(np.abs(V_node_F - V_node_B) / V_node_F) > 1e-3:
        V_node_B = V_node_F.copy()

        # Calculate load currents
        I_load = (P_bus[1:, 1] - j_elec * P_bus[1:, 2]).reshape((-1,1)) / 3 / np.conj(V_node_F)

        # Calculate node currents
        I_node = I_load + j_elec * omega * np.multiply(mat_C, V_node_F)

        # Update node voltages
        V_node_F = U_NB / np.sqrt(3) - np.dot(mat_Z, np.dot(mat_BR, I_node))

    # Calculate branch currents
    I_branches = np.zeros((N_nodes - 1, 3))
    I_branches[:, 0] = np.arange(2, N_nodes + 1)  # Node numbers
    I_branches[:, 1] = np.abs(np.dot(mat_BR, I_node)).reshape((-1))  # Current magnitudes

    # Sort branches2 by the third column and assign Imax
    aa = branches[np.argsort(branches[:, 1])]
    I_branches[:, 2] = aa[:, 5]  # Imax values

    # Calculate losses
    pertes = 3 * np.sum(np.real(np.diagonal(mat_Z) * I_branches[:, 1] * np.conjugate(I_branches[:, 1]))) * 1e-6

    # Calculate node voltages (magnitude and phase)
    U_node = np.ones((N_nodes, 3)) * U_NB
    U_node[1:, 1] = (np.abs(V_node_F) * np.sqrt(3)).reshape((-1)) # Voltage magnitudes
    U_node[1:, 2] = (np.angle(V_node_F) * 180 / np.pi).reshape((-1))  # Voltage phases
    U_node[0, 2] = 0  # Reference node phase
    U_node[:, 0] = np.arange(1, N_nodes + 1)  # Node numbers

    # Convert voltage magnitudes to kV
    U_node[:, 1] *= 1e-3

    return U_node, pertes, I_branches
