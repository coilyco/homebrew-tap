class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.698.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aos-darwin-arm64"
    sha256 "c74522ccee8422583f34033fb1e68f94a6c7876635605d622bd70a38f4801806"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aoscompose-darwin-arm64"
      sha256 "c74522ccee8422583f34033fb1e68f94a6c7876635605d622bd70a38f4801806"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aosguard-darwin-arm64"
      sha256 "0604a02c21194951c9718b9614f05e7c0005cea71c0f1e2f7932835ab8f278ff"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bb96ec42ccf8327f9778f0647b22fa5637405a12ba52ae73dec685b8166d5e96"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aos-linux-amd64"
      sha256 "9f893a0247f661a2a2b00151534b3834391cfa0c4d0dc10ee455be5da76b9835"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aoscompose-linux-amd64"
        sha256 "9f893a0247f661a2a2b00151534b3834391cfa0c4d0dc10ee455be5da76b9835"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aosguard-linux-amd64"
        sha256 "dc94045959f453b18c9243f3ca983ca2fef331afb2d6b9b0007f1b8a5fa3df8a"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aterm-linux-amd64"
        sha256 "eed8cd1c751e44ed3651580ae26e0a0796ee1086007f613af6b63ea952dcade7"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aos-linux-arm64"
      sha256 "25c9f84b1566e74947453986dfac52d836a15717eea0593b2c86359d7829f2a0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aoscompose-linux-arm64"
        sha256 "25c9f84b1566e74947453986dfac52d836a15717eea0593b2c86359d7829f2a0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aosguard-linux-arm64"
        sha256 "ca43f30b4c8ffde4b4ca8dea89a68283d5db8ef1f3ff190f315fce41cf90bdbd"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.698.0/aterm-linux-arm64"
        sha256 "afe7f99e36eab1be19ef52a034500e7d08445d9e767379a99815e3dba46468a6"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
