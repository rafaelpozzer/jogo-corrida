class_name Superficie
extends RefCounted
## Tipos de piso. O corpo de colisão informa o tipo no metadado "superficie".

enum Tipo { ASFALTO, ZEBRA, GRAMA, BRITA }

const ADERENCIA: Array[float] = [1.0, 0.92, 0.55, 0.5]
## Multiplica a resistência ao rolamento do pneu.
const ROLAMENTO: Array[float] = [1.0, 1.6, 7.0, 16.0]


static func de(colisor: Object) -> Tipo:
	return colisor.get_meta(&"superficie", Tipo.ASFALTO) if colisor else Tipo.ASFALTO
