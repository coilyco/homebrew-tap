class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.846.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aos-darwin-arm64"
    sha256 "35d41416ce2c2a8c4f3895725487f6992fcb180cc00adfd0f4d93ca57a04aa90"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aoscompose-darwin-arm64"
      sha256 "35d41416ce2c2a8c4f3895725487f6992fcb180cc00adfd0f4d93ca57a04aa90"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aosguard-darwin-arm64"
      sha256 "c41fb21d81fc11911db3af83dddd28e4c8923c46de8c9383b37b7cc18026f350"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c392ca0b6ec3aaf6991f5c86fdf4923bbed97343ac8b0b9fee61551ff5c7c122"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aos-linux-amd64"
      sha256 "d852295b3c6ee4094ff7f3dc0e840a54f9158fcda3555e68e2245f8e4c31005d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aoscompose-linux-amd64"
        sha256 "d852295b3c6ee4094ff7f3dc0e840a54f9158fcda3555e68e2245f8e4c31005d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aosguard-linux-amd64"
        sha256 "0a0dbc20a9b11e3b7b2929482522b362c4bceba6f27768000a226a5b302ee78d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/treehouse-linux-amd64"
        sha256 "22dbf0f586673d3ad49e73ccdaef3c37f49cd8b5a177998a687461dd8f8ec50c"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aos-linux-arm64"
      sha256 "ee365c5ab0617cc49ea0d1fefce3de130f22e13569b210d04c1f4ff777e496fa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aoscompose-linux-arm64"
        sha256 "ee365c5ab0617cc49ea0d1fefce3de130f22e13569b210d04c1f4ff777e496fa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/aosguard-linux-arm64"
        sha256 "78c2d1d0921e124b4723a159d0adbde1027d10d95a12786ec6b41e7771eb32a8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.846.0/treehouse-linux-arm64"
        sha256 "929206e7357fcf6e13531a7150d072fcad40aeb67031f06b2d176a6da7f4084f"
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
