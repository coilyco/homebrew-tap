class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.656.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aos-darwin-arm64"
    sha256 "0fabd0a89ce57726c1886440d8cd0ae670966f2113118c200cf66bb346bcb15a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aoscompose-darwin-arm64"
      sha256 "0fabd0a89ce57726c1886440d8cd0ae670966f2113118c200cf66bb346bcb15a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aosguard-darwin-arm64"
      sha256 "811ac36a1354d0fd8d4d9064b33d0bac0cbdbdddf41f4a50cd92f1b67c1df43c"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "37902f7fc14d441ace68836fa7fcf1ed68783dbeb93aac4e6c3a8b4222840c78"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aos-linux-amd64"
      sha256 "a3d15eb801f2f64adab2e70146d26fb04d2dbec7d8a2845c4d9b1999f1094bbd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aoscompose-linux-amd64"
        sha256 "a3d15eb801f2f64adab2e70146d26fb04d2dbec7d8a2845c4d9b1999f1094bbd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aosguard-linux-amd64"
        sha256 "461c97f0cb92fb039622ca503b7ab856033ef6ba90f410b8b6e01508e13bc178"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aterm-linux-amd64"
        sha256 "625cb344dadd94f8ef55297e3427ee437d388e1c931a7666fa819b95ca0e862f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aos-linux-arm64"
      sha256 "4fe81871d8870fd8d12d9a913a49b54639a31ccd952d951079e0939012737fa3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aoscompose-linux-arm64"
        sha256 "4fe81871d8870fd8d12d9a913a49b54639a31ccd952d951079e0939012737fa3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aosguard-linux-arm64"
        sha256 "d3f505a43e21ae6d0648504f8aa43839e91977670c78588f021c972abe0b1678"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.656.0/aterm-linux-arm64"
        sha256 "7f780678ef3152d08411c96e34e0a032487941b2b5d0f2a55c5ab26e4435da88"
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
