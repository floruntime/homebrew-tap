class Flo < Formula
  desc "Streams, queues, KV, workflows and processing in one runtime"
  homepage "https://github.com/floruntime/flo"
  version "0.1.0-dev.25"
  license "Apache-2.0"

  depends_on macos: :sequoia

  on_macos do
    on_arm do
      url "https://github.com/floruntime/flo/releases/download/v0.1.0-dev.25/flo-aarch64-macos.tar.gz"
      sha256 "04c9d36edbbf3a9cb28a9486f6752c35ea7db4b7d804142cd7d1caca16a8031a"
    end
    on_intel do
      url "https://github.com/floruntime/flo/releases/download/v0.1.0-dev.25/flo-x86_64-macos.tar.gz"
      sha256 "16a36ece2397091d0d6c378436f918e721152d97a2a83fb222508d64980fe915"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/floruntime/flo/releases/download/v0.1.0-dev.25/flo-aarch64-linux.tar.gz"
      sha256 "31287eec6fbdfc910a91b1275e121c468854419be01eadf66a0639c44045c497"
    end
    on_intel do
      url "https://github.com/floruntime/flo/releases/download/v0.1.0-dev.25/flo-x86_64-linux.tar.gz"
      sha256 "2e2f35bd768bf0bb2c2075cf2b68ad8f8d469e574535a717375633310b89963f"
    end
  end

  def install
    check_cpu_floor if OS.linux?
    bin.install "flo"
  end

  # The binaries need hardware CRC32C: x86-64-v2, or ARMv8 with CRC. Below that
  # flo stops with an illegal instruction, so refuse here. The same check is in
  # flo's scripts/install.sh and packaging/scripts/preinstall.sh.
  def check_cpu_floor
    flags = Hardware::CPU.flags || []
    needed, own_flag = if Hardware::CPU.arm?
      [%w[crc32], "fp"]
    else
      [%w[cx16 lahf_lm pni popcnt sse4_1 sse4_2 ssse3], "fpu"]
    end
    # Empty, or another arch's line (under emulation cpuinfo describes the host).
    unless flags.include?(own_flag)
      opoo "Could not read this CPU's flags; flo needs an x86-64-v2 CPU or ARMv8 with CRC."
      return
    end
    missing = needed - flags
    return if missing.empty?

    odie "flo needs an x86-64-v2 CPU or ARMv8 with CRC; this CPU lacks: #{missing.join(" ")}."
  end

  def caveats
    <<~EOS
      Start a server for this machine, with no key and the dashboard on
      http://127.0.0.1:9002:
        flo server start --dev
      Without --dev, clients need a key and there is no dashboard. Clients
      connect on port 9000 (set FLO_ENDPOINT to point the CLI elsewhere).
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/flo version")
  end
end
