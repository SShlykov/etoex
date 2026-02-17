defmodule Etoex.Integration.JsonPlaceholderTest do
  use ExUnit.Case, async: false

  @moduletag :integration

  test "runs pipeline against jsonplaceholder.typicode.com" do
    tls_opts =
      if Code.ensure_loaded?(:certifi) and function_exported?(:certifi, :cacertfile, 0) do
        [verify: :verify_peer, cacertfile: :certifi.cacertfile()]
      else
        [verify: :verify_none]
      end

    client =
      Etoex.client(
        base_url: "https://jsonplaceholder.typicode.com",
        tls: tls_opts,
        recv_timeout: 30_000
      )

    ops = [
      %{
        request: {:get, "/posts/1"},
        save: %{
          POST_ID: "id",
          USER_ID: "userId"
        }
      },
      %{
        request: {:get, "/users/<USER_ID>"},
        save: %{
          USERNAME: "username"
        }
      },
      %{
        request: {:get, "/posts"},
        save: %{
          FIRST_POST_ID: "[0].id"
        }
      },
      %{
        request: {:get, "/posts/<FIRST_POST_ID>"}
      }
    ]

    {:ok, report} = Etoex.run(client, ops)

    assert report.assigns["POST_ID"] == "1"
    assert report.assigns["USER_ID"] == "1"
    assert report.assigns["FIRST_POST_ID"] == "1"
    assert report.assigns["USERNAME"] == "Bret"

    assert Enum.map(report.results, &elem(&1, 0)) == [0, 1, 2, 3]
    assert Enum.map(report.results, fn {_i, r} -> r.status end) == [200, 200, 200, 200]

    {_0, r0} = Enum.at(report.results, 0)
    assert r0.body["id"] == 1
    assert r0.body["userId"] == 1

    {_1, r1} = Enum.at(report.results, 1)
    assert r1.body["id"] == 1
    assert r1.body["username"] == "Bret"

    {_3, r3} = Enum.at(report.results, 3)
    assert r3.body["id"] == 1
  end
end
