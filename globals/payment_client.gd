extends Node

signal purchase_finished(group: String, look_id: String, success: bool, message: String)

const SERVER_URL := "http://127.0.0.1:5000"

var _http: HTTPRequest
var _busy := false


func _ready() -> void:
	_http = HTTPRequest.new()
	add_child(_http)


func buy_skin(item_id: String, group: String, look_id: String) -> void:
	if _busy:
		return

	_busy = true

	# Zatraži Payten sesiju od servera.
	var order := await _request_json(
		SERVER_URL + "/api/create-order",
		HTTPClient.METHOD_POST,
		{"item_id": item_id, "player_id": "test-player"}
	)

	if order.has("_error"):
		_finish(group, look_id, false, "Ne mogu da napravim porudžbinu: " + str(order["_error"]))
		return

	var order_id := str(order.get("order_id", ""))
	var pay_url := str(order.get("pay_url", ""))

	if order_id.is_empty() or pay_url.is_empty():
		_finish(group, look_id, false, "Server nije vratio order_id ili pay_url.")
		return

	# Otvori Payten stranicu u pregledaču.
	var open_error := OS.shell_open(pay_url)
	if open_error != OK:
		_finish(group, look_id, false, "Ne mogu da otvorim Payten stranicu.")
		return

	# Proverava status svake 2 sekunde, najduže sat vremena.
	for attempt in range(1800):
		await get_tree().create_timer(2.0).timeout

		var status_data := await _request_json(
			SERVER_URL + "/api/order/" + order_id,
			HTTPClient.METHOD_GET
		)

		if status_data.has("_error"):
			continue

		var status := str(status_data.get("status", ""))

		if status == "PAID":
			# Izgled se otključava tek nakon potvrde servera.
			Looks.select(group, look_id)
			_finish(group, look_id, true, "Plaćanje potvrđeno. Izgled je otključan.")
			return
			#payment successful

		if status == "FAILED":
			_finish(group, look_id, false, "Plaćanje nije prošlo.")
			return

	_finish(group, look_id, false, "Isteklo je vreme za proveru plaćanja.")


func _request_json(url: String, method: int, payload: Dictionary = {}) -> Dictionary:
	var headers := PackedStringArray(["Content-Type: application/json"])
	var body := JSON.stringify(payload) if method == HTTPClient.METHOD_POST else ""

	var error := _http.request(url, headers, method, body)
	if error != OK:
		return {"_error": "Greška pri slanju zahteva: " + str(error)}

	var response: Array = await _http.request_completed
	var response_code: int = response[1]
	var response_body: PackedByteArray = response[3]

	if response_code < 200 or response_code >= 300:
		return {"_error": "Server je vratio HTTP " + str(response_code)}

	var parsed: Variant = JSON.parse_string(response_body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {"_error": "Odgovor servera nije ispravan JSON objekat."}

	return parsed


func _finish(group: String, look_id: String, success: bool, message: String) -> void:
	_busy = false
	purchase_finished.emit(group, look_id, success, message)
