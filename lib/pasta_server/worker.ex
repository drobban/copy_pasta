defmodule PastaServer.Worker do
  use GenServer
  require Logger

  # Starts the worker with a client socket
  def start_link(socket) do
    GenServer.start_link(__MODULE__, socket)
  end

  # Callbacks
  def init(socket) do
    {:ok, socket, {:continue, :recv_data}}
  end

  def handle_continue(:recv_data, socket) do
    case :gen_tcp.recv(socket, 0) do
      {:ok, data} ->
        # id = Base.url_encode64(:crypto.strong_rand_bytes(6), padding: false)
        id = CopyPasta.Naming.Generator.mnemonic()

        # File.write!("uploads/#{id}.txt", data)
        Logger.info(data)

        # Send response to the client
        :gen_tcp.send(socket, "https://pasta.dev/#{id}\n")
        :gen_tcp.close(socket)

      {:error, reason} ->
        IO.puts("Client disconnected: #{inspect(reason)}")
        :gen_tcp.close(socket)
    end

    {:stop, :normal, socket}
  end
end
