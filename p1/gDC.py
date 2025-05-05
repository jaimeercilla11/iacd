def mcd_euclides(a,b):
    while a != b:
        if a > b:
            a = a - b
        else:
            b = b - a
    return a

num1 = int(input("Ingrese el primer numero: "))
num2 = int(input("Ingrese el segundo numero: "))

resultado = mcd_euclides(num1, num2)

print(f"el MCD de {num1} y {num2} es: {resultado}")