require "json"

class KnowboardLsp < Formula
  desc "Language server for Knowboard"
  homepage "https://knowboard.dev"
  version "0.3.0"

  on_macos do
    on_arm do
      url "https://github.com/knowboard/knowboard/releases/download/v#{version}/knowboard-lsp-aarch64-apple-darwin.tar.gz"
      sha256 "959790323102d877c3b6cfe4315fa9c8dc5939e170b251dc866ab4dc54eb70d4"
    end
    on_intel do
      url "https://github.com/knowboard/knowboard/releases/download/v#{version}/knowboard-lsp-x86_64-apple-darwin.tar.gz"
      sha256 "de86ac89485d087826f19ca600d4f4d23405626f25f6f080864a6f96bea4239c"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/knowboard/knowboard/releases/download/v#{version}/knowboard-lsp-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "24f5c4277efa2dc4e7848baed7cf5cb7599f73b0853386629f6a41a6934b9017"
    end
    on_intel do
      url "https://github.com/knowboard/knowboard/releases/download/v#{version}/knowboard-lsp-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "a645ec04010995404a212e34f99f12e31259e2a681c71ca057f3a18a6c3acc8c"
    end
  end

  def install
    bin.install "knowboard-lsp"
  end

  test do
    IO.popen([bin/"knowboard-lsp"], "r+") do |io|
      # Use the LSP protocol to check that the binary responds
      request = JSON.generate(
        jsonrpc: "2.0", id: 1, method: "initialize",
        params: { processId: nil, rootUri: nil, capabilities: {} },
      )
      io.write("Content-Length: #{request.bytesize}\r\n\r\n#{request}")
      io.flush

      length = nil
      while (line = io.gets) && line != "\r\n"
        length = line.split(":", 2).last.to_i if line.downcase.start_with?("content-length:")
      end
      refute_nil length
      response = JSON.parse(io.read(length))
      assert_equal 1, response["id"]
      assert response.fetch("result").fetch("capabilities")
      io.close_write
    end
  end
end
