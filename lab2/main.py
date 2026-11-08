KEYWORDS = {
    "int",
    "float",
    "if",
    "while",
    "cin",
    "cout",
    "using",
    "namespace",
    "iostream",
    "include",
    "std",
    "return",
    "main"
}
OPERATORS = {
    "=",
    "+",
    "-",
    "*",
    "/",
    "<",
    ">",
    "<=",
    ">=",
    "&&",
    "||",
    "<<",
    ">>",
    "==",
    "!=",
}
DELIMITERS = {";", ",", "(", ")", "[", "]", "{", "}", "#"}

LETTERS = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ")
DIGITS = set("0123456789")

CODURI_ATOMI = {"ID": 0, "CONST": 1}

current_code = 2
for kw in sorted(KEYWORDS):
  CODURI_ATOMI[kw] = current_code
  current_code += 1

for op in sorted(OPERATORS, key=lambda x: (-len(x), x)):
  CODURI_ATOMI[op] = current_code
  current_code += 1

for delim in sorted(DELIMITERS):
  CODURI_ATOMI[delim] = current_code
  current_code += 1


class AFD:

  def __init__(self, transitions, start_state, final_states):
    self.transitions = transitions  # dict: (stare, simbol) -> stare_urmatoare
    self.start_state = start_state
    self.final_states = final_states

  def _transit(self, state, char):
    cheie_tranzitie = (state, char)
    if cheie_tranzitie in self.transitions:
      return self.transitions[cheie_tranzitie]
    return None

  def get_longest_prefix(self, source, start_index):
    current_state = self.start_state
    i = start_index
    last_accepting_len = 0

    while i < len(source):
      char = source[i]
      next_state = self._transit(current_state, char)
      if next_state is None:
        break
      current_state = next_state
      i += 1
      if current_state in self.final_states:
        last_accepting_len = i - start_index

    if last_accepting_len > 0:
      return source[start_index : start_index + last_accepting_len]
    return None



def create_identifier_afd():
  transitions = {}
  for l in LETTERS:
    transitions[("q0", l)] = "q_id"
    transitions[("q_id", l)] = "q_id"
  for d in DIGITS:
    transitions[("q_id", d)] = "q_id"
  return AFD(transitions, "q0", {"q_id"})


# 2. AFD pentru Constante intregi
def create_integer_afd():
  transitions = {}
  oct_digits = set("01234567")
  bin_digits = set("01")
  hex_chars = set("abcdefABCDEF")

  for d in "123456789":
    transitions[("q0", d)] = "q_dec"
    transitions[("q_dec", d)] = "q_dec"
  for d in DIGITS:
    transitions[("q_dec", d)] = "q_dec"

  transitions[("q0", "0")] = "q_zero"

  for d in oct_digits:
    transitions[("q_zero", d)] = "q_oct"
    transitions[("q_oct", d)] = "q_oct"

  for x in "xX":
    transitions[("q_zero", x)] = "q_hex"
  for d in DIGITS:
    transitions[("q_hex", d)] = "q_hex_val"
    transitions[("q_hex_val", d)] = "q_hex_val"
  for h in hex_chars:
    transitions[("q_hex", h)] = "q_hex_val"
    transitions[("q_hex_val", h)] = "q_hex_val"

  for b in "bB":
    transitions[("q_zero", b)] = "q_bin"
  for d in bin_digits:
    transitions[("q_bin", d)] = "q_bin_val"
    transitions[("q_bin_val", d)] = "q_bin_val"

  accept_states = {
      "q_zero",
      "q_dec",
      "q_oct",
      "q_bin_val",
      "q_hex_val",
      "q_u",
      "q_l",
      "q_ll",
      "q_ul",
      "q_ull",
  }
  base_accepted = {"q_zero", "q_dec", "q_oct", "q_bin_val", "q_hex_val"}
  for st in base_accepted:
    transitions[(st, "u")] = "q_u"
    transitions[(st, "U")] = "q_u"
    transitions[(st, "l")] = "q_l"
    transitions[(st, "L")] = "q_l"

  transitions[("q_u", "l")] = "q_ul"
  transitions[("q_u", "L")] = "q_ul"
  transitions[("q_l", "u")] = "q_ul"
  transitions[("q_l", "U")] = "q_ul"
  transitions[("q_l", "l")] = "q_ll"
  transitions[("q_l", "L")] = "q_ll"
  transitions[("q_ll", "u")] = "q_ull"
  transitions[("q_ll", "U")] = "q_ull"

  return AFD(
      transitions,
      "q0",
      accept_states.union({"q_u", "q_l", "q_ll", "q_ul", "q_ull"}),
  )


# 3. AFD pentru Constante Reale
def create_real_afd():
  transitions = {}
  for d in "123456789":
    transitions[("q0", d)] = "q_int_part"
    transitions[("q_int_part", d)] = "q_int_part"
  for d in DIGITS:
    transitions[("q_int_part", d)] = "q_int_part"

  transitions[("q0", "0")] = "q_zero_part"
  transitions[("q_int_part", ".")] = "q_dot"
  transitions[("q_zero_part", ".")] = "q_dot"

  for d in DIGITS:
    transitions[("q_dot", d)] = "q_real"
    transitions[("q_real", d)] = "q_real"

  return AFD(transitions, "q0", {"q_real"})


# Instanțiere automate
id_afd = create_identifier_afd()
int_afd = create_integer_afd()
real_afd = create_real_afd()


def tokenize_source(source):
  tokens = []
  i = 0
  line_nr = 1

  while i < len(source):
    current = source[i]

    if current == "\n":
      line_nr += 1
      i += 1
      continue

    if current.isspace():
      i += 1
      continue


    if i + 1 < len(source):
      two_char = source[i : i + 2]
      if two_char in OPERATORS:
        tokens.append(("OPERATOR", two_char, line_nr))
        i += 2
        continue


    real_token = real_afd.get_longest_prefix(source, i)
    int_token = int_afd.get_longest_prefix(source, i)
    id_token = id_afd.get_longest_prefix(source, i)

    candidates = []
    if real_token:
      candidates.append(("CONST", real_token))
    if int_token:
      candidates.append(("CONST", int_token))
    if id_token:
      if id_token in KEYWORDS:
        candidates.append(("KEYWORD", id_token))
      else:
        candidates.append(("IDENTIFIER", id_token))

    if candidates:
      best_type, best_val = max(candidates, key=lambda x: len(x[1]))
      tokens.append((best_type, best_val, line_nr))
      i += len(best_val)
      continue

    # 3. String literals (pentru mesaje cout)
    if current == '"':
      start = i
      i += 1
      while i < len(source) and source[i] != '"' and source[i] != "\n":
        i += 1
      if i < len(source) and source[i] == '"':
        i += 1
      token = source[start:i]
      tokens.append(("CONST", token, line_nr))
      continue

    if current in OPERATORS:
      tokens.append(("OPERATOR", current, line_nr))
      i += 1
      continue

    if current in DELIMITERS:
      tokens.append(("DELIMITER", current, line_nr))
      i += 1
      continue

    # 6. Eroare lexicală
    tokens.append(("LEXICAL ERROR", current, line_nr))
    i += 1

  return tokens


def main():
  filename = "cod_sursa.txt"

  try:
    with open(filename, "r", encoding="utf-8") as file:
      source = file.read()
  except FileNotFoundError:
    print(f"Eroare: Fișierul {filename} nu a fost găsit.")
    return

  tokens = tokenize_source(source)

  lexical_errors = [t for t in tokens if t[0] == "LEXICAL ERROR"]
  if lexical_errors:
    print("Erori lexicale detectate:")
    for _, err_val, l in lexical_errors:
      print(f"Eroare '{err_val}' la linia {l}")

  ts_set = set()
  for token_type, value, _ in tokens:
    if token_type in ("IDENTIFIER", "CONST"):
      ts_set.add(value)

  ts_list = sorted(list(ts_set))
  ts_mapping = {symbol: idx + 1 for idx, symbol in enumerate(ts_list)}

  fip = []
  for token_type, value, _ in tokens:
    if token_type == "LEXICAL ERROR":
      continue
    if token_type in ("KEYWORD", "OPERATOR", "DELIMITER"):
      code = CODURI_ATOMI.get(value, -1)
      fip.append((code, ""))
    elif token_type in ("IDENTIFIER", "CONST"):
      code = (
          CODURI_ATOMI["ID"] if token_type == "IDENTIFIER" else CODURI_ATOMI["CONST"]
      )
      position = ts_mapping[value]
      fip.append((code, position))

  with open("TS.txt", "w", encoding="utf-8") as ts_file:
    for idx, symbol in enumerate(ts_list, start=1):
      ts_file.write(f"{idx:<16} | {symbol:<20}\n")

  with open("FIP.txt", "w", encoding="utf-8") as fip_file:
    for code, pos in fip:
      fip_file.write(f"{str(code):<10} | {str(pos):<12}\n")

  print("Succes!")


if __name__ == "__main__":
  main()