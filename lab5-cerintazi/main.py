EPSILON = "*"

def este_regulara(cale_fisier: str) -> bool:
    with open(cale_fisier, "r", encoding="utf-8") as f:
        linii = [linie.strip() for linie in f if linie.strip()]

    if not linii:
        return False

    interzise_in_dreapta = set()
    parti_drepte = []

    for linie in linii:
        if "->" not in linie:
            return False

        stanga, dreapta = linie.split("->", 1)
        stanga = stanga.strip()
        dreapta = dreapta.strip()

        if not (len(stanga) == 1 and stanga.isupper()):
            return False

        if dreapta == EPSILON:
            interzise_in_dreapta.add(stanga)
            continue

        if len(dreapta) == 1 and dreapta.islower():
            continue

        if len(dreapta) == 2 and dreapta[0].islower() and dreapta[1].isupper():
            parti_drepte.append(dreapta[1])
            continue

        return False

    for dreapta in parti_drepte:
        if dreapta in interzise_in_dreapta:
            return False

    return True


for fisier in ["gramatica.txt", "gramatica-gresita.txt"]:
    try:
        rezultat = este_regulara(fisier)
        print(f"{fisier}: {'ESTE regulara' if rezultat else 'NU este regulara'}")
    except FileNotFoundError:
        print(f"{fisier}: fisierul nu exista")