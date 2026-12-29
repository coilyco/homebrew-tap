class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1145.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aos-darwin-arm64"
    sha256 "79fe1acf4c8683b80c6c6d449b8a8ca263c02bcb6d76f078c343dfab35c7739c"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aoscompose-darwin-arm64"
      sha256 "79fe1acf4c8683b80c6c6d449b8a8ca263c02bcb6d76f078c343dfab35c7739c"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aosguard-darwin-arm64"
      sha256 "8b948f311fd44add30c69f6bcbdd2e0ffc7dd33c500150701e7c682e9cf7ce38"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4ae8b0bc03010aa1f450337e91c3156bc0cc9c163c2a0b3248cccf99baef3d86"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aos-linux-amd64"
      sha256 "dba7c6a82673a1daa73b1ed687b222a6bd1d50db609f407a6ff8522fd75eec32"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aoscompose-linux-amd64"
        sha256 "dba7c6a82673a1daa73b1ed687b222a6bd1d50db609f407a6ff8522fd75eec32"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aosguard-linux-amd64"
        sha256 "f11502f6df17b5c79a977cfbe5eec7a04813a856992bd7970d9360f313c59c53"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/treehouse-linux-amd64"
        sha256 "e850ca8d304b1fac4b71143b080479d51745a542fbf3131af8bd4fad3fc99d39"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aos-linux-arm64"
      sha256 "ac48f40001eab188ddccbe3491fa6bd846f1cd1db91ff8b0c7de76c382e6af8c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aoscompose-linux-arm64"
        sha256 "ac48f40001eab188ddccbe3491fa6bd846f1cd1db91ff8b0c7de76c382e6af8c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/aosguard-linux-arm64"
        sha256 "b5491336427cd8ce3ab2ee97f48377b5d07ef0f81598f5b7fb7b5ab292dc9f11"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1145.0/treehouse-linux-arm64"
        sha256 "696bd83c3f1375ab772c72cbcc84145f10337171794e0f5a20be2f2b6a053971"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
