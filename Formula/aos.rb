class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.729.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aos-darwin-arm64"
    sha256 "08d87a503131eac57dcda1a06aa5be1643c4d765c36d76ea48d62ce001ca5615"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aoscompose-darwin-arm64"
      sha256 "08d87a503131eac57dcda1a06aa5be1643c4d765c36d76ea48d62ce001ca5615"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aosguard-darwin-arm64"
      sha256 "2f0f19f741164e8d999cc48af3e805bac7286a99247fc81a26e652762d17608c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4dfe30552b0acfd87e66ec179f5ab059f403de5518816a8d4928b2261a171dff"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aos-linux-amd64"
      sha256 "1eba5ad08a1714ab61557e1bf9be4581afb1b3d14717c97fe8546d651cc8d7a0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aoscompose-linux-amd64"
        sha256 "1eba5ad08a1714ab61557e1bf9be4581afb1b3d14717c97fe8546d651cc8d7a0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aosguard-linux-amd64"
        sha256 "bf8a8ab98ebe4d1a51587f62044e2293e4f01cf3de210560729deb7d0976e854"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/treehouse-linux-amd64"
        sha256 "ef752eec06b35e1a4d92410df01c66670ce2a6f563c052b737526c62d960c441"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aos-linux-arm64"
      sha256 "294b5a2ff06bf55e40d996c3e4f0d459c4eb0870b19e941f3269a33ce2d9ad9a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aoscompose-linux-arm64"
        sha256 "294b5a2ff06bf55e40d996c3e4f0d459c4eb0870b19e941f3269a33ce2d9ad9a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/aosguard-linux-arm64"
        sha256 "a2fb1257384b7c51736ce8127ecbfce9f348ad03ee6f36c8add22771b0938241"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.729.0/treehouse-linux-arm64"
        sha256 "12652a719d2c91514bdce414edb989e228dc36ba1b6e43c968076b5f9e3968bb"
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
