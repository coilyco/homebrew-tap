class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1076.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aos-darwin-arm64"
    sha256 "a7bc0c98b615ae0ad5e9cfda3c491ec7e2d3406887b9159d9c58279e1d798333"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aoscompose-darwin-arm64"
      sha256 "a7bc0c98b615ae0ad5e9cfda3c491ec7e2d3406887b9159d9c58279e1d798333"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aosguard-darwin-arm64"
      sha256 "912119f9d10cafb23afc11e26e38daaf45551c4554db22b06e98323c5bb1cb90"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "68846365ea66a747826c47f60364931e438ac4624b0c7494fd550aa1de379d6a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aos-linux-amd64"
      sha256 "daacdd651f00b011a3784d2f4a134a164042ee187f01fb1dab6dd86c36cb4c1b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aoscompose-linux-amd64"
        sha256 "daacdd651f00b011a3784d2f4a134a164042ee187f01fb1dab6dd86c36cb4c1b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aosguard-linux-amd64"
        sha256 "3d90cfbd35467caa5102786f05e7d590c84bafed1f091c239767ff54a5b39299"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/treehouse-linux-amd64"
        sha256 "26c059c4804db048f1e7d168e85bb317a6c18802f9313b1e59bab60631aade40"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aos-linux-arm64"
      sha256 "f39b42e763e6d31b9fbb1f40ccd9113080a9d65493aa334719c57df5fe5703e1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aoscompose-linux-arm64"
        sha256 "f39b42e763e6d31b9fbb1f40ccd9113080a9d65493aa334719c57df5fe5703e1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/aosguard-linux-arm64"
        sha256 "1c0ab4a9c33046e1698e0fd28c4a29e0474004716bec8f4733472dfae5fc3646"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1076.0/treehouse-linux-arm64"
        sha256 "32ca55e07ad4562add178897d93da2f26e3d43c0e4b7689489078b06e1aa7ea9"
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
