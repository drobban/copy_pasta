defmodule PastaServer.Listener do
  use GenServer
  require Logger

  def start_link(port) do
    GenServer.start_link(__MODULE__, port, name: __MODULE__)
  end

  def init(port) do
    {:ok, listen_socket} =
      :gen_tcp.listen(port, [:binary, packet: :raw, active: false, reuseaddr: true])

    Logger.info("Listening on port #{port}...")

    # Kick off accepting loop
    send(self(), :accept)
    {:ok, listen_socket}
  end

  def handle_info(:accept, listen_socket) do
    case :gen_tcp.accept(listen_socket) do
      {:ok, client_socket} ->
        # Spawn a worker under the DynamicSupervisor
        {:ok, _pid} =
          DynamicSupervisor.start_child(
            PastaServer.WorkerSupervisor,
            {PastaServer.Worker, client_socket}
          )

        # start over.
        send(self(), :accept)

      {:error, reason} ->
        Logger.error("Failed to accept connection: #{inspect(reason)}")
    end

    {:noreply, listen_socket}
  end
end
