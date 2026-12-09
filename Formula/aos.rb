class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.816.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aos-darwin-arm64"
    sha256 "3c78cba76b2a25befac3923b19e50fb4e0e0b2f38a87f69d9c0bc68a6cb9840b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aoscompose-darwin-arm64"
      sha256 "3c78cba76b2a25befac3923b19e50fb4e0e0b2f38a87f69d9c0bc68a6cb9840b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aosguard-darwin-arm64"
      sha256 "2cc55412f79e999bcf0c7038295f0adaaa2e4604201714f10835a0d426dae969"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e6375198ea0aac7a7b00265b1dd26081232eca1a3b925a20ad42a42188b14317"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aos-linux-amd64"
      sha256 "8c0588eddec7d72ff4bb90cff4a4c3510561d836ab649821ecacbabd3b7cd19d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aoscompose-linux-amd64"
        sha256 "8c0588eddec7d72ff4bb90cff4a4c3510561d836ab649821ecacbabd3b7cd19d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aosguard-linux-amd64"
        sha256 "739f58c359ccd8d0dea9eb139d43185fc9451f6ca4a7a1a15cfe953d853476a0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/treehouse-linux-amd64"
        sha256 "247ef540464e4f0e5ba9bb764a23f44d16753d8f87dd17efe9937876b714b67a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aos-linux-arm64"
      sha256 "eeedee4c2b6e5123f229a51ec7cd4184a23f11cafbede165b6c95a724786964d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aoscompose-linux-arm64"
        sha256 "eeedee4c2b6e5123f229a51ec7cd4184a23f11cafbede165b6c95a724786964d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/aosguard-linux-arm64"
        sha256 "a5e27bbd540e3dafaad4fd93e3b3e856085daac495eb4f8c6660e710e59484a7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.816.0/treehouse-linux-arm64"
        sha256 "faba26b2af758673a5df8c58bca3b1776948bc04fa5e3e0b8e181dbf586da220"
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
