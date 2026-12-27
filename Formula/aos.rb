class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1083.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/aos-darwin-arm64"
    sha256 "35b8f795c0b6725e8540e4b7ec414e9564e000a9fbf8816395b815feb814f649"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/aoscompose-darwin-arm64"
      sha256 "35b8f795c0b6725e8540e4b7ec414e9564e000a9fbf8816395b815feb814f649"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/aosguard-darwin-arm64"
      sha256 "c0da44693f8ae7175cc35c9a96421c33d9b4bc2378b9ebfeb9fb9e115e7f60a7"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "3331d7b3a1d395b4be6288d914b3cd4ff1682b35bd022d23194aed61b0be9beb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/aos-linux-amd64"
      sha256 "825cec8e00fad46ceb647a51cbdcd449704b20dae2b56a482183b61783e7d099"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/aoscompose-linux-amd64"
        sha256 "825cec8e00fad46ceb647a51cbdcd449704b20dae2b56a482183b61783e7d099"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/aosguard-linux-amd64"
        sha256 "ce07ba48448b23c3749e47aa061e4168524cc32eb4fc13f8666ad143bb1920c0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1083.0/treehouse-linux-amd64"
        sha256 "32a6760053c4f31a72c536724eb57340b78ecdb8e6026c681d0d8fde9687f8ae"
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
