class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.857.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aos-darwin-arm64"
    sha256 "153a9511d883e14782cc461197021be7cd0a623bf0ecc74a9e61ea92970d2e33"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aoscompose-darwin-arm64"
      sha256 "153a9511d883e14782cc461197021be7cd0a623bf0ecc74a9e61ea92970d2e33"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aosguard-darwin-arm64"
      sha256 "94aab0d33a990b59ed6abeb27073bbd3f1fe48f5cd9d860ab799d770822c8d64"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "32f2810b19e61b24e6bbdde3da4e3999f8f5c3682a4fe9d478ab75cbfb5c805b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aos-linux-amd64"
      sha256 "5936b495ce5d145cbd1e88e4701167865b32cc43a62ced3b364088eb28b4c911"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aoscompose-linux-amd64"
        sha256 "5936b495ce5d145cbd1e88e4701167865b32cc43a62ced3b364088eb28b4c911"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aosguard-linux-amd64"
        sha256 "c11932c2be37a07c8a2bf2cbb7a6202a543cce6235861905424dfca3946936b3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/treehouse-linux-amd64"
        sha256 "f080116fb7bacd657c26622b6f77378f1c7f576f627cdda9652cfa7e09a44c4e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aos-linux-arm64"
      sha256 "4b0791bd04c4bb32504cd18ebbd57c4e9566cad36f2e475d1eedc527f287e946"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aoscompose-linux-arm64"
        sha256 "4b0791bd04c4bb32504cd18ebbd57c4e9566cad36f2e475d1eedc527f287e946"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/aosguard-linux-arm64"
        sha256 "30accd308fd06aa4184fe648080af8982a18149710c0bc9a8d6d9b1975b28d6e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.857.0/treehouse-linux-arm64"
        sha256 "01a1cbbb1165871333ab46d3937441e13bac6db9e5df03f4920856d8f4cd0ff5"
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
