class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1091.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/aos-darwin-arm64"
    sha256 "73fe2c82fd359e16256a279d9e143c33092eeb91bafa26136091ce9d098b6dd0"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/aoscompose-darwin-arm64"
      sha256 "73fe2c82fd359e16256a279d9e143c33092eeb91bafa26136091ce9d098b6dd0"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/aosguard-darwin-arm64"
      sha256 "2dc857f9ae924ca4de04a42241de0a6f11315c6f3a5ebc78a08b0cf6dbfbff27"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ef7380fc5fdfebc5b4ebc30e8b96d47c628e9b292c6ef204620e14825542cce7"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/aos-linux-amd64"
      sha256 "db063bc42b9af1690d326f45002d2eb1bb1afb5497f9f1b28d8588685ab949bf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/aoscompose-linux-amd64"
        sha256 "db063bc42b9af1690d326f45002d2eb1bb1afb5497f9f1b28d8588685ab949bf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/aosguard-linux-amd64"
        sha256 "03b15b7e9b7cc2164d2cc916260f163acdfa073d5f072d76a85987d8c7575eda"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1091.0/treehouse-linux-amd64"
        sha256 "9a09485a675305ba0a740cf59304c706653cfa05316515b0153e7c03a6039e0e"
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
