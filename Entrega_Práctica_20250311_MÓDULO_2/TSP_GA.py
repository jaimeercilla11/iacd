import numpy as np
import random

CITIES = np.array([[0, 0], [1, 5], [5, 2], [6, 6], [8, 3]])

def calculate_distance(cities):
    num_cities = len(cities)
    distance_matrix = np.zeros((num_cities, num_cities))
    for i in range(num_cities):
        for j in range(num_cities):
            distance_matrix[i, j] = np.linalg.norm(cities[i] - cities[j])
    return distance_matrix

def create_route(number_cities):
    return np.random.permutation(number_cities)

def calculate_route_distance(route, distance_matrix):
    distance = 0.0
    for i in range(len(route) - 1):
        distance += distance_matrix[route[i], route[i + 1]]
    distance += distance_matrix[route[-1], route[0]]  # Return to the start
    return distance

def crossover(parent1, parent2):
    start, end = sorted(random.sample(range(len(parent1)), 2))
    child = [None] * len(parent1)
    child[start:end] = parent1[start:end]
    
    pointer = 0
    for city in parent2:
        if city not in child:
            while child[pointer] is not None:
                pointer += 1
            child[pointer] = city
    return child

def mutate(child, mutation_ratio):
    for swapped in range(len(child)):
        if random.random() < mutation_ratio:
            swap_with = random.randint(0, len(child) - 1)
            child[swapped], child[swap_with] = child[swap_with], child[swapped]
    return child

def genetic_algorithm(cities, population_size=50, generations=500, mutation_ratio=0.1):
    distance_matrix = calculate_distance(cities)
    population = [create_route(len(cities)) for _ in range(population_size)]
    
    for generation in range(generations):
        population = sorted(population, key=lambda route: calculate_route_distance(route, distance_matrix))
        next_generation = population[: population_size // 2]
        
        for _ in range(population_size // 2):
            parent1, parent2 = random.sample(next_generation, 2)
            child = crossover(parent1, parent2)
            next_generation.append(mutate(child, mutation_ratio))
        
        population = next_generation
    
    best_route = population[0]
    return best_route, calculate_route_distance(best_route, distance_matrix)

best_route, best_distance = genetic_algorithm(CITIES)
print("Best route:", best_route)
print("Best distance:", best_distance)