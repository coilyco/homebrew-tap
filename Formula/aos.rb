class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1070.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aos-darwin-arm64"
    sha256 "ba7c190a5e14f09babd5c6c0cd4f3618fe0ce365f9e47203662856db26e7a291"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aoscompose-darwin-arm64"
      sha256 "ba7c190a5e14f09babd5c6c0cd4f3618fe0ce365f9e47203662856db26e7a291"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aosguard-darwin-arm64"
      sha256 "019518293c1aedc09709f5cfdd67da2a2af3187517ecaa5dac1d67dfee08948f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2ddb33bbdd72a6da6804188f0c18f59c228049d45e2ee5cc4fdc8eb4e5cceb78"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aos-linux-amd64"
      sha256 "0c362acf5d54380f2a0e6fe5020df2d79ec5b577bcc3f397297039b2d04e65e0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aoscompose-linux-amd64"
        sha256 "0c362acf5d54380f2a0e6fe5020df2d79ec5b577bcc3f397297039b2d04e65e0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aosguard-linux-amd64"
        sha256 "4f0e9018c7691e226bfbd3146c29f57185b79044f11b868d836870fe7aa5fec2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/treehouse-linux-amd64"
        sha256 "228c254dab7a04b1f6464711cc36f2eb7d76669e0103c73a68f2219b4baae803"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aos-linux-arm64"
      sha256 "66e55dbe1eb05fc34e71747447301185302ac7642150fca17dfdf671267b0e6c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aoscompose-linux-arm64"
        sha256 "66e55dbe1eb05fc34e71747447301185302ac7642150fca17dfdf671267b0e6c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/aosguard-linux-arm64"
        sha256 "eeeb572742ba78ed0b46b932ce9b36c1ed0e640b753541aaf31a48487dce8fb6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1070.0/treehouse-linux-arm64"
        sha256 "c2e54dcc068491fec584932b7b5ea40f888316de7394964184e59f1d813f7241"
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
