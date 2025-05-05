def dijkstra(grafo, inicio):
    no_visitados = list(grafo.keys())  
    distancias = {nodo: float('inf') for nodo in grafo}  
    distancias[inicio] = 0  

    while no_visitados:
        nodo_actual = min(no_visitados, key=lambda nodo: distancias[nodo])

        for vecino, peso in grafo[nodo_actual].items():
            nueva_distancia = distancias[nodo_actual] + peso
            if nueva_distancia < distancias[vecino]:
                distancias[vecino] = nueva_distancia  
        no_visitados.remove(nodo_actual)  

    return distancias

grafo = {
    'A': {'B': 4, 'C': 1},
    'B': {'A': 4, 'C': 2, 'D': 5},
    'C': {'A': 1, 'B': 2, 'D': 8, 'E': 10},
    'D': {'B': 5, 'C': 8, 'E': 2},
    'E': {'C': 10, 'D': 2}
}

nodo_inicio = input("Ingrese el nodo de inicio: ").strip().upper()

if nodo_inicio not in grafo:
    print("El nodo no existe en el grafo.")
else:
    rutas_mas_cortas = dijkstra(grafo, nodo_inicio)
    print("\nDistancias más cortas desde el nodo", nodo_inicio)
    for nodo, distancia in rutas_mas_cortas.items():
        print(f"Distancia a {nodo}: {distancia}")
