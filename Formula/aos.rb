class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1057.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aos-darwin-arm64"
    sha256 "ac9b84350c54048dec9436acd02bd28764e114b44ce21950f405a7c8db7ddffa"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aoscompose-darwin-arm64"
      sha256 "ac9b84350c54048dec9436acd02bd28764e114b44ce21950f405a7c8db7ddffa"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aosguard-darwin-arm64"
      sha256 "9fc703de03c4148305d2219af661d223c8c64eda3835ca34d8891148442039eb"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "17ef89b36029f76de5319079e139569f33833db683aebe76d68e7052dc29e842"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aos-linux-amd64"
      sha256 "89cbfdd9f68015f88b67cbc98c7e31a3bc248b9eba62add7cd3d29ce694b98fe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aoscompose-linux-amd64"
        sha256 "89cbfdd9f68015f88b67cbc98c7e31a3bc248b9eba62add7cd3d29ce694b98fe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aosguard-linux-amd64"
        sha256 "722c4b00f6cd20070f620cd59fa4bdea7509b6ad96e90767ef754eb6ffd74ec9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/treehouse-linux-amd64"
        sha256 "c276d016267aa12e149ceba9da023226d762c51b05a2db5d273434a924f6e9cb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aos-linux-arm64"
      sha256 "1668417f6362c86c838e4355610ea87b2cce64efa4fcdef89e986a308b58fe65"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aoscompose-linux-arm64"
        sha256 "1668417f6362c86c838e4355610ea87b2cce64efa4fcdef89e986a308b58fe65"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/aosguard-linux-arm64"
        sha256 "64a669834b5b0a1c1cecd8ee1cc6cddd7f4f9f226239576f0c086927cc52fba7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1057.0/treehouse-linux-arm64"
        sha256 "66b4c01b061754982a8db8a5d3021eed32f7b88998824e3a450af88cec087981"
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
