class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.938.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aos-darwin-arm64"
    sha256 "6ba35a4aa579c912ddcfc5d4dfe9b14443755e132f166d90e34e819c69befa76"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aoscompose-darwin-arm64"
      sha256 "6ba35a4aa579c912ddcfc5d4dfe9b14443755e132f166d90e34e819c69befa76"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aosguard-darwin-arm64"
      sha256 "44a7c7d31163e905667498b373124eedb03bd9afea02aec24cdcfbf39e78f2dd"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f47d124048e0eef9ab27e409b7c756eafe3d956997de07069a2b7e3ce814697d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aos-linux-amd64"
      sha256 "178d3b562450909f112ce5a1c879cc6e852f8b6061b5b513bb32f0aa655ebad3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aoscompose-linux-amd64"
        sha256 "178d3b562450909f112ce5a1c879cc6e852f8b6061b5b513bb32f0aa655ebad3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aosguard-linux-amd64"
        sha256 "286e2df2f30442eac2ba3a0a5fbca78a6e2973bebb4ccbab0366aa4652f303a5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/treehouse-linux-amd64"
        sha256 "fd7bbee89e78680474b2fba153261f51528b5df2f2b86e9190cf4f4c0b2b8213"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aos-linux-arm64"
      sha256 "b7d9b64d012e6af12e593cba7041475392eae0ff61aead95c59ff89ca8c333bb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aoscompose-linux-arm64"
        sha256 "b7d9b64d012e6af12e593cba7041475392eae0ff61aead95c59ff89ca8c333bb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/aosguard-linux-arm64"
        sha256 "b8e317b6b83c1e7c139009a00b2d94a08593c507d0371b8a3496977ed5b8fa59"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.938.0/treehouse-linux-arm64"
        sha256 "a5349aefb0f80ab9fdc4d5a79d49170cf3bc46181ff0940fd667ea7327010921"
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
