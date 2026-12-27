class_name Cast
# Les habitués.
const PATRON := {"couleur": Color("5a6b8f"), "chapeau": "patron", "voix": 0.7}
const MAMIE := {"couleur": Color("c79be0"), "chapeau": "mamie", "voix": 1.35}
const CRITIQUE := {"couleur": Color("7b5ea8"), "chapeau": "critique", "voix": 0.85}
const GAMIN := {"couleur": Color("ffb03a"), "chapeau": "gamin", "voix": 1.7}
const POLICE := {"couleur": Color("4f86d9"), "chapeau": "policier", "voix": 0.8}
const VOLEUR := {"couleur": Color("8d93a8"), "chapeau": "voleur", "voix": 0.9}
const ROCK := {"couleur": Color("e0465f"), "chapeau": "rockeur", "voix": 1.05}
const CHANTIER := {"couleur": Color("ff8f3a"), "chapeau": "chantier", "voix": 0.75}
const DOC := {"couleur": Color("e8f2f2"), "chapeau": "docteur", "voix": 1.0}
const STAR := {"couleur": Color("ff7fb5"), "chapeau": "star", "voix": 1.3}
const NOEUD := {"couleur": Color("3fb7b0"), "chapeau": "noeud", "voix": 1.1}

static func anyone() -> Dictionary:
	return [MAMIE, CRITIQUE, GAMIN, POLICE, ROCK, CHANTIER, STAR, NOEUD].pick_random()
