defmodule Etoex.JsonPathTest do
  use ExUnit.Case, async: true

  test "parses and gets values with indexes" do
    body = %{
      "data" => %{"items" => [%{"id" => 10}, %{"id" => 20}]}
    }

    assert Etoex.JsonPath.parse("data.items[0].id") == ["data", "items", 0, "id"]
    assert Etoex.JsonPath.get(body, "data.items[1].id") == 20
    assert Etoex.JsonPath.get([%{"id" => 7}], "[0].id") == 7
  end
end
