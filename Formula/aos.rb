class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.908.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aos-darwin-arm64"
    sha256 "2d60c40fcac0a2501e9f60adb50ae34889c971c3ec5424888d17c107bf6ab513"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aoscompose-darwin-arm64"
      sha256 "2d60c40fcac0a2501e9f60adb50ae34889c971c3ec5424888d17c107bf6ab513"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aosguard-darwin-arm64"
      sha256 "6118f1efd6503a0d41abafcbd091d8224c7e1c2535bafca8d5456633af611287"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f02235f34015764aa37ff911fe95f072fb332504f09feaa98ee95871d82d17c9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aos-linux-amd64"
      sha256 "838776abc2c14516898814e1774a4dcd84d58e75671fb3a671f843b6a775e250"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aoscompose-linux-amd64"
        sha256 "838776abc2c14516898814e1774a4dcd84d58e75671fb3a671f843b6a775e250"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aosguard-linux-amd64"
        sha256 "cc0125a2798c95c052112d9fe966fb3a408fd1324b0b5c6d9ad70f089b2094dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/treehouse-linux-amd64"
        sha256 "9054244e406b2b796bfe913f2d39bbdc212fff4b0b359a3f31434f3f35959e3e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aos-linux-arm64"
      sha256 "8f4c47ef161868991d7a626d772771149943932ca49ea897f9b4aa14ac46af24"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aoscompose-linux-arm64"
        sha256 "8f4c47ef161868991d7a626d772771149943932ca49ea897f9b4aa14ac46af24"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/aosguard-linux-arm64"
        sha256 "3a108b0b2fa35838c86fabac185c73e2f21ef83239e5b0fee4edef3bb3e1bffe"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.908.0/treehouse-linux-arm64"
        sha256 "b88ff05bceed972ef32afb9693c61550826dd192e6de8b1884454e0a4c61a6cf"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
