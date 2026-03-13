import numpy as np

def matrices_PF_radial(branches, node_NB):
    """
    Return necessary matrices to compute load-flow.
    
    Parameters
    ---
    branches: numpy.ndarray[Nnodes-1,6]
        The branches data, a ligne for each branch and columns with informations: Nup, Ndown, R, X, C, Imax
    node_NB: int
        Number of the slack node (source HTB)
    
    Returns
    ---
    N: int
        Number of nodes
    Z: numpy.ndarray[Nnodes-1;Nnodes-1]
        Impedances series between each node and the base node.
        Matrice to compute the voltage drop in each node based on current in each branch.
    BR: numpy.ndarray[Nnodes-1,Nnodes-1]
        Matrice that link the currents of each branch and the currents injected/drawn from the downstream nodes.
    C: numpy.ndarray[Nnodes,1]
        Capacity on each node.
    """

    nodes = np.unique(branches[:, 0:2]) # list of nodes, [1,2,3,...,12]
    N = len(nodes) # number of nodes
    
    Z = np.zeros((N-1, N-1), dtype=complex)
    BR = np.zeros((N-1, N-1))
    for branch in branches:
        Nu = int(branch[0]) # upstream node
        Nd = int(branch[1]) # downstream node
        Nd0 = Nd # original downstream node
        R, X = branch[2], branch[3]
        Z[Nd-2, Nd-2] = R + 1j * X
        BR[Nd-2, Nd-2] = 1
        while Nu != node_NB:
            Nd = Nu
            BR[Nd-2, Nd0-2] = 1
            pos, = np.where(branches[:,1] == Nd)[0] # index of upper branch
            R, X = branches[pos,2], branches[pos,3]
            Z[Nd0-2, Nd-2] = R + 1j * X
            Nu = int(branches[pos,0])

    C = np.zeros((N-1,1))
    for branch in branches:
        node = int(branch[1]) # downstream node
        C[node-2] = branch[4] / 2 # branch capacity
        for branch2 in branches:
            # find branches connected to the downstream node
            if branch2[0] == node:
                C[node-2] += branch2[4] / 2

    return N, Z, BR, C
