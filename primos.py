# Mostrar números primos entre 1 y 250
# Guardarlos en results.txt

def es_primo(n):
    if n < 2:
        return False
    for i in range(2, int(n**0.5) + 1):
        if n % i == 0:
            return False
    return True

with open("results.txt", "w") as archivo:
    for numero in range(1, 251):
        if es_primo(numero):
            archivo.write(str(numero) + "\n")

print("Números primos guardados en results.txt")
