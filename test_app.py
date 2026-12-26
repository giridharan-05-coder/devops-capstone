def test_home_route(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_DIR", str(tmp_path))

    import app

    app.app.config["TESTING"] = True
    client = app.app.test_client()

    response = client.get("/")

    assert response.status_code == 200
